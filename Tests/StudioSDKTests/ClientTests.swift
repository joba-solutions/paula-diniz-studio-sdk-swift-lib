import Foundation
import Testing
@testable import StudioSDK

@Suite("StudioClient", .serialized)
struct StudioClientTests {
    @Test("home sends the bearer token and decodes GET /")
    func homeSendsBearerAndDecodesHome() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        let homeData = try Fixture.data("home")
        StubURLProtocol.configure { _ in .ok(homeData) }

        let client = makeClient(baseURL: baseURL, session: session, token: "secret-token")
        let home = try await client.home()

        #expect(home.links.count == 13)
        let links = try resolveHome(home)
        #expect(links.categories.href == "/categories")

        #expect(StubURLProtocol.requests.count == 1)
        let request = try #require(StubURLProtocol.requests.first)
        #expect(request.url?.absoluteString == "https://api.studio.example.com/")
        #expect(request.method == "GET")
        #expect(request.headers["Authorization"] == "Bearer secret-token")
        #expect(request.headers["Accept"] == "application/json")
    }

    @Test("get decodes the categories collection")
    func getDecodesCategories() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        let categoriesData = try Fixture.data("categories")
        StubURLProtocol.configure { _ in .ok(categoriesData) }

        let links = try homeLinks()
        let client = makeClient(baseURL: baseURL, session: session)
        let collection = try await client.get(links.categories)

        let ids = collection.categories.map { $0.id }
        #expect(ids == [
            "pets",
            "animals",
            "portraits",
            "murals",
            "other",
            "landscapes",
        ])
        #expect(StubURLProtocol.requests.count == 1)
        let request = try #require(StubURLProtocol.requests.first)
        #expect(request.url?.absoluteString == "https://api.studio.example.com/categories")
        #expect(request.method == "GET")
        #expect(request.headers["Authorization"] == "Bearer access-token")
    }

    @Test("get expands the artwork placeholder and decodes the work")
    func getExpandsArtworkLink() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        let artworkData = try Fixture.data("artwork")
        StubURLProtocol.configure { _ in .ok(artworkData) }

        let links = try homeLinks()
        let client = makeClient(baseURL: baseURL, session: session)
        let artwork = try await client.get(
            links.artwork,
            params: ["id": "01JX8Z5K4M6Q2R7T9V1W3Y5A7B"]
        )

        #expect(artwork.id == "01JX8Z5K4M6Q2R7T9V1W3Y5A7B")
        #expect(artwork.published)
        #expect(StubURLProtocol.requests.count == 1)
        let request = try #require(StubURLProtocol.requests.first)
        #expect(
            request.url?.absoluteString
                == "https://api.studio.example.com/artworks/01JX8Z5K4M6Q2R7T9V1W3Y5A7B"
        )
    }

    @Test("get expands the media placeholder and decodes the media")
    func getExpandsMediaLink() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        let mediaData = try Fixture.data("media")
        StubURLProtocol.configure { _ in .ok(mediaData) }

        let links = try homeLinks()
        let client = makeClient(baseURL: baseURL, session: session)
        let media = try await client.get(
            links.media,
            params: ["id": "01JX8Z5K4M6Q2R7T9V1W3Y5A7M"]
        )

        #expect(media.id == "01JX8Z5K4M6Q2R7T9V1W3Y5A7M")
        #expect(media.status == .ready)
        #expect(media.derivatives.count == 12)
        #expect(StubURLProtocol.requests.count == 1)
        let request = try #require(StubURLProtocol.requests.first)
        #expect(
            request.url?.absoluteString
                == "https://api.studio.example.com/media/01JX8Z5K4M6Q2R7T9V1W3Y5A7M"
        )
    }

    @Test("get filters artworks with query parameters")
    func getFiltersArtworksWithQuery() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        let artworksData = try Fixture.data("artworks")
        StubURLProtocol.configure { _ in .ok(artworksData) }

        let links = try homeLinks()
        let client = makeClient(baseURL: baseURL, session: session, token: "secret-token")
        let collection = try await client.get(links.artworks, query: ["published": "true"])

        #expect(collection.artworks.count == 2)
        #expect(StubURLProtocol.requests.count == 1)
        let request = try #require(StubURLProtocol.requests.first)
        #expect(
            request.url?.absoluteString
                == "https://api.studio.example.com/artworks?published=true"
        )
        #expect(request.method == "GET")
        #expect(request.headers["Authorization"] == "Bearer secret-token")
    }

    @Test("get follows a typed link built from a wire link")
    func getFollowsWireLink() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        let artworksData = try Fixture.data("artworks")
        StubURLProtocol.configure { _ in .ok(artworksData) }

        let collection: ArtworkCollection = try Fixture.decode(ArtworkCollection.self, "artworks")
        let nextWire = try #require(collection.links.next)
        let client = makeClient(baseURL: baseURL, session: session)
        let page = try await client.get(Link<ArtworkCollection>(nextWire))

        #expect(page.artworks.count == 2)
        #expect(StubURLProtocol.requests.count == 1)
        let request = try #require(StubURLProtocol.requests.first)
        #expect(
            request.url?.absoluteString
                == "https://api.studio.example.com\(nextWire.href)"
        )
    }

    @Test(arguments: ["ftp://api.studio.example.com", "/relative"])
    func rejectsInvalidBaseURL(_ rawURL: String) async throws {
        let baseURL = try #require(URL(string: rawURL))
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        StubURLProtocol.configure { _ in .ok(Data()) }

        let client = makeClient(baseURL: baseURL, session: session)

        do {
            _ = try await client.home()
            Issue.record("expected StudioError.invalidBaseURL")
        } catch let error as StudioError {
            #expect(error == .invalidBaseURL)
        } catch {
            Issue.record("unexpected error: \(error)")
        }

        #expect(StubURLProtocol.requests.isEmpty)
    }

    @Test(arguments: [
        "https://other.example.com/categories",
        "https://api.studio.example.com:8443/categories",
    ])
    func rejectsLinkOutsideBase(_ href: String) async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        StubURLProtocol.configure { _ in .ok(Data()) }
        let client = makeClient(baseURL: baseURL, session: session)
        let link = Link<CategoryCollection>(href: href, rel: "categories", httpMethod: "GET")

        do {
            _ = try await client.get(link)
            Issue.record("expected StudioError.invalidLink")
        } catch let error as StudioError {
            #expect(error == .invalidLink(rel: "categories"))
        } catch {
            Issue.record("unexpected error: \(error)")
        }

        #expect(StubURLProtocol.requests.isEmpty)
    }

    @Test("get rejects a non-GET link before sending a request")
    func rejectsNonGetLink() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        StubURLProtocol.configure { _ in .ok(Data()) }
        let links = try homeLinks()
        let client = makeClient(baseURL: baseURL, session: session)
        let create = Link<Home>(links.createArtwork)

        do {
            _ = try await client.get(create)
            Issue.record("expected StudioError.unsupportedMethod")
        } catch let error as StudioError {
            #expect(error == .unsupportedMethod(rel: "create-artwork", method: "POST"))
        } catch {
            Issue.record("unexpected error: \(error)")
        }

        #expect(StubURLProtocol.requests.isEmpty)
    }

    @Test("retries a 429 GET and decodes the eventual success")
    func retries429ThenSucceeds() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        let categoriesData = try Fixture.data("categories")
        let responses: [StubResponse] = [
            .ok(Data(), status: 429),
            .ok(categoriesData),
        ]
        StubURLProtocol.configure { request in
            responses[min(request.attempt, responses.count - 1)]
        }

        let links = try homeLinks()
        let client = makeClient(baseURL: baseURL, session: session)
        let collection = try await client.get(links.categories)

        #expect(collection.categories.count == 6)
        #expect(StubURLProtocol.requests.count == 2)
    }

    @Test("retries a 503 GET and decodes the eventual success")
    func retries503ThenSucceeds() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        let artworksData = try Fixture.data("artworks")
        let responses: [StubResponse] = [
            .ok(Data(), status: 503),
            .ok(artworksData),
        ]
        StubURLProtocol.configure { request in
            responses[min(request.attempt, responses.count - 1)]
        }

        let links = try homeLinks()
        let client = makeClient(baseURL: baseURL, session: session)
        let collection = try await client.get(links.artworks)

        #expect(collection.artworks.count == 2)
        #expect(StubURLProtocol.requests.count == 2)
    }

    @Test("stops after three attempts on a 503")
    func stopsAfterThreeAttempts() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        StubURLProtocol.configure { _ in .ok(Data(), status: 503) }

        let log = AttemptLog()
        let links = try homeLinks()
        let client = makeClient(
            baseURL: baseURL,
            session: session,
            retryDelay: { attempt in await log.record(attempt) }
        )

        do {
            _ = try await client.get(links.artworks)
            Issue.record("expected ApiError")
        } catch let error as ApiError {
            #expect(error.status == 503)
            #expect(error.body == nil)
            #expect(error.wwwAuthenticate == nil)
        } catch {
            Issue.record("unexpected error: \(error)")
        }

        #expect(StubURLProtocol.requests.count == 3)
        let attempts = await log.attempts
        #expect(attempts == [0, 1])
    }

    @Test(arguments: [400, 404])
    func doesNotRetryClientError(_ status: Int) async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        let body = Data("{\"message\":\"Not found\"}".utf8)
        StubURLProtocol.configure { _ in .ok(body, status: status) }

        let client = makeClient(baseURL: baseURL, session: session)

        do {
            _ = try await client.home()
            Issue.record("expected ApiError for \(status)")
        } catch let error as ApiError {
            #expect(error.status == status)
            #expect(error.body == ErrorResponse(message: "Not found", errors: nil))
        } catch {
            Issue.record("unexpected error: \(error)")
        }

        #expect(StubURLProtocol.requests.count == 1)
    }

    @Test("does not retry a cancelled request")
    func doesNotRetryCancelledRequest() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        StubURLProtocol.configure { _ in .cancelled }

        let client = makeClient(baseURL: baseURL, session: session)

        var threw = false
        do {
            _ = try await client.home()
        } catch {
            threw = true
        }

        #expect(threw)
        #expect(StubURLProtocol.requests.count == 1)
    }

    @Test("maps a failed response to ApiError with status, body, and www-authenticate")
    func mapsApiError() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        let body = Data("{\"message\":\"Unauthorized\"}".utf8)
        let challenge = "Bearer error=\"invalid_token\""
        StubURLProtocol.configure { _ in
            .ok(body, status: 401, headers: ["WWW-Authenticate": challenge])
        }

        let client = makeClient(baseURL: baseURL, session: session)

        do {
            _ = try await client.home()
            Issue.record("expected ApiError")
        } catch let error as ApiError {
            #expect(error.status == 401)
            #expect(error.body == ErrorResponse(message: "Unauthorized", errors: nil))
            #expect(error.wwwAuthenticate == challenge)
            #expect(error.errorDescription == "HTTP 401: Unauthorized")
        } catch {
            Issue.record("unexpected error: \(error)")
        }

        #expect(StubURLProtocol.requests.count == 1)
    }

    @Test("maps field errors from an error response")
    func mapsFieldErrors() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        let body = Data(
            "{\"message\":\"The artwork cannot be published.\",\"errors\":{\"title\":\"Title is required.\"}}".utf8
        )
        StubURLProtocol.configure { _ in .ok(body, status: 422) }

        let links = try homeLinks()
        let client = makeClient(baseURL: baseURL, session: session)

        do {
            _ = try await client.get(links.artworks)
            Issue.record("expected ApiError")
        } catch let error as ApiError {
            #expect(error.status == 422)
            #expect(error.body?.message == "The artwork cannot be published.")
            #expect(error.body?.errors == ["title": "Title is required."])
            #expect(error.wwwAuthenticate == nil)
        } catch {
            Issue.record("unexpected error: \(error)")
        }

        #expect(StubURLProtocol.requests.count == 1)
    }

    @Test("maps a non-JSON error body to a nil ErrorResponse")
    func mapsNonJsonErrorBody() async throws {
        let baseURL = try testBaseURL()
        let session = makeStubSession()
        defer { session.invalidateAndCancel() }
        StubURLProtocol.configure { _ in .ok(Data("not json".utf8), status: 400) }

        let client = makeClient(baseURL: baseURL, session: session)

        do {
            _ = try await client.home()
            Issue.record("expected ApiError")
        } catch let error as ApiError {
            #expect(error.status == 400)
            #expect(error.body == nil)
            #expect(error.wwwAuthenticate == nil)
            #expect(error.errorDescription == "HTTP 400")
        } catch {
            Issue.record("unexpected error: \(error)")
        }

        #expect(StubURLProtocol.requests.count == 1)
    }
}

private func homeLinks() throws -> HomeLinks {
    try resolveHome(try Fixture.decode(Home.self, "home"))
}

private func makeClient(
    baseURL: URL,
    session: URLSession,
    token: String = "access-token"
) -> StudioClient {
    StudioClient(
        baseURL: baseURL,
        tokenSource: TestTokenSource(token),
        session: session,
        retryDelay: { _ in }
    )
}

private func makeClient(
    baseURL: URL,
    session: URLSession,
    token: String = "access-token",
    retryDelay: @escaping @Sendable (Int) async throws -> Void
) -> StudioClient {
    StudioClient(
        baseURL: baseURL,
        tokenSource: TestTokenSource(token),
        session: session,
        retryDelay: retryDelay
    )
}
