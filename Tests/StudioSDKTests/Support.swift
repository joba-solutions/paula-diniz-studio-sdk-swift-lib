import Foundation
import os
@testable import StudioSDK

enum Fixture {
    enum LoadError: Error, Sendable {
        case missing(String)
        case invalid(String)
    }

    static func data(_ name: String) throws -> Data {
        guard let url = Bundle.module.url(forResource: name, withExtension: "json", subdirectory: "Fixtures") else {
            throw LoadError.missing(name)
        }
        return try Data(contentsOf: url)
    }

    static func decode<T: Decodable>(_ type: T.Type, _ name: String) throws -> T {
        try JSONDecoder().decode(type, from: data(name))
    }

    static func home(removing rels: [String]) throws -> Home {
        let data = try data("home")
        guard var object = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              var links = object["links"] as? [String: Any]
        else {
            throw LoadError.invalid("home")
        }
        for rel in rels {
            _ = links.removeValue(forKey: rel)
        }
        object["links"] = links
        let modified = try JSONSerialization.data(withJSONObject: object)
        return try JSONDecoder().decode(Home.self, from: modified)
    }
}

struct TestTokenSource: TokenSource {
    let value: String

    init(_ value: String = "access-token") {
        self.value = value
    }

    func token() async throws -> String {
        value
    }
}

actor AttemptLog {
    private(set) var attempts: [Int] = []

    func record(_ attempt: Int) {
        attempts.append(attempt)
    }
}

struct StubRequest: Sendable {
    let url: URL?
    let method: String
    let headers: [String: String]
    let attempt: Int
}

enum StubResponse: Sendable {
    case success(status: Int, headers: [String: String], body: Data)
    case cancelled

    static func ok(_ body: Data, status: Int = 200, headers: [String: String] = [:]) -> StubResponse {
        .success(status: status, headers: headers, body: body)
    }
}

final class StubURLProtocol: URLProtocol {
    private struct State: Sendable {
        var handler: @Sendable (StubRequest) -> StubResponse
        var requests: [StubRequest]
    }

    private static let state = OSAllocatedUnfairLock(
        initialState: State(
            handler: { _ in .cancelled },
            requests: []
        )
    )

    static func configure(_ handler: @escaping @Sendable (StubRequest) -> StubResponse) {
        state.withLock { value in
            value = State(handler: handler, requests: [])
        }
    }

    static var requests: [StubRequest] {
        state.withLock { $0.requests }
    }

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func stopLoading() {}

    override func startLoading() {
        let url = request.url
        let method = request.httpMethod ?? "GET"
        let headers = request.allHTTPHeaderFields ?? [:]
        let response = Self.state.withLock { value -> StubResponse in
            let stubRequest = StubRequest(
                url: url,
                method: method,
                headers: headers,
                attempt: value.requests.count
            )
            value.requests.append(stubRequest)
            return value.handler(stubRequest)
        }

        switch response {
        case let .success(status, responseHeaders, body):
            guard let url else {
                client?.urlProtocol(self, didFailWithError: URLError(.badURL))
                return
            }
            guard let httpResponse = HTTPURLResponse(
                url: url,
                statusCode: status,
                httpVersion: "HTTP/1.1",
                headerFields: responseHeaders
            ) else {
                client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
                return
            }
            client?.urlProtocol(self, didReceive: httpResponse, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: body)
            client?.urlProtocolDidFinishLoading(self)
        case .cancelled:
            client?.urlProtocol(self, didFailWithError: URLError(.cancelled))
        }
    }
}

func makeStubSession() -> URLSession {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [StubURLProtocol.self]
    return URLSession(configuration: configuration)
}

func testBaseURL() throws -> URL {
    guard let url = URL(string: "https://api.studio.example.com") else {
        throw Fixture.LoadError.invalid("base URL")
    }
    return url
}
