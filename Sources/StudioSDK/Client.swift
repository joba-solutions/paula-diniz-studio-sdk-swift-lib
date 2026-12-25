import Foundation

public protocol TokenSource: Sendable {
    func token() async throws -> String
}

public enum StudioError: Error, LocalizedError, Equatable, Sendable {
    case missingHomeLink(String)
    case invalidBaseURL
    case invalidLink(rel: String)
    case unsupportedMethod(rel: String, method: String)

    public var errorDescription: String? {
        switch self {
        case let .missingHomeLink(name):
            return "home document missing link \"\(name)\""
        case .invalidBaseURL:
            return "base URL must be absolute HTTP or HTTPS"
        case let .invalidLink(rel):
            return "link \"\(rel)\" points outside the API base"
        case let .unsupportedMethod(rel, method):
            return "link \"\(rel)\" uses unsupported method \(method); get requires GET"
        }
    }
}

public struct ApiError: Error, LocalizedError, Sendable, Equatable {
    public let status: Int
    public let body: ErrorResponse?
    public let wwwAuthenticate: String?

    public var errorDescription: String? {
        if let message = body?.message, !message.isEmpty {
            return "HTTP \(status): \(message)"
        }
        return "HTTP \(status)"
    }
}

public struct StudioClient: Sendable {
    private static let maxAttempts = 3
    private static let requestTimeout: TimeInterval = 30
    private static let homeLink = Link<Home>(href: "/", rel: "home", httpMethod: "GET")

    private let baseURL: URL
    private let tokenSource: any TokenSource
    private let session: URLSession
    private let timeout: TimeInterval
    private let retryDelay: @Sendable (Int) async throws -> Void

    public init(baseURL: URL, tokenSource: TokenSource, session: URLSession = .shared) {
        self.init(
            baseURL: baseURL,
            tokenSource: tokenSource,
            session: session,
            timeout: StudioClient.requestTimeout,
            retryDelay: { attempt in
                try await StudioClient.sleepBeforeRetry(attempt)
            }
        )
    }

    init(
        baseURL: URL,
        tokenSource: TokenSource,
        session: URLSession = .shared,
        timeout: TimeInterval = 30,
        retryDelay: @escaping @Sendable (Int) async throws -> Void
    ) {
        self.baseURL = baseURL
        self.tokenSource = tokenSource
        self.session = session
        self.timeout = timeout
        self.retryDelay = retryDelay
    }

    public func home() async throws -> Home {
        return try await get(Self.homeLink)
    }

    public func get<Result: Decodable>(
        _ link: Link<Result>,
        params: [String: String] = [:],
        query: [String: String] = [:]
    ) async throws -> Result {
        let expanded = link.expand(params).withQuery(query)
        guard expanded.httpMethod == "GET" else {
            throw StudioError.unsupportedMethod(rel: expanded.rel, method: expanded.httpMethod)
        }
        let data = try await fetch(expanded)
        return try JSONDecoder().decode(Result.self, from: data)
    }

    private func fetch<Result>(_ link: Link<Result>, attempt: Int = 0) async throws -> Data {
        do {
            return try await perform(link)
        } catch let error as ApiError {
            guard Self.isRetryable(error.status), attempt + 1 < Self.maxAttempts else {
                throw error
            }
            if Task.isCancelled {
                throw CancellationError()
            }
            try await retryDelay(attempt)
            return try await fetch(link, attempt: attempt + 1)
        }
    }

    private func perform<Result>(_ link: Link<Result>) async throws -> Data {
        let url = try resolve(href: link.href, rel: link.rel)
        let token = try await tokenSource.token()

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = timeout
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            let body = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw ApiError(
                status: httpResponse.statusCode,
                body: body,
                wwwAuthenticate: httpResponse.value(forHTTPHeaderField: "WWW-Authenticate")
            )
        }
        return data
    }

    private func resolve(href: String, rel: String) throws -> URL {
        guard let baseScheme = baseURL.scheme?.lowercased(),
              baseScheme == "http" || baseScheme == "https",
              let baseHost = baseURL.host,
              !baseHost.isEmpty
        else {
            throw StudioError.invalidBaseURL
        }
        guard let url = URL(string: href, relativeTo: baseURL)?.absoluteURL,
              let scheme = url.scheme?.lowercased(),
              scheme == baseScheme,
              url.host?.lowercased() == baseHost.lowercased(),
              url.port == baseURL.port
        else {
            throw StudioError.invalidLink(rel: rel)
        }
        return url
    }

    private static func isRetryable(_ status: Int) -> Bool {
        switch status {
        case 429, 500, 502, 503, 504:
            return true
        default:
            return false
        }
    }

    private static func sleepBeforeRetry(_ attempt: Int) async throws {
        let base = 400 * (1 << attempt)
        let jitter = Int.random(in: 0..<200)
        try await Task.sleep(for: .milliseconds(Int64(base + jitter)))
    }
}
