import Testing
@testable import StudioSDK

@Suite("Link")
struct LinkTests {
    @Test("expands the templated artwork link")
    func expandsArtworkLink() throws {
        let links = try resolveHome(try Fixture.decode(Home.self, "home"))
        let expanded = links.artwork.expand(["id": "01ARZ3NDEKTSV4RRFFQ69G5F02"])

        #expect(expanded.href == "/artworks/01ARZ3NDEKTSV4RRFFQ69G5F02")
        #expect(expanded.rel == "artwork")
        #expect(expanded.httpMethod == "GET")
        #expect(!expanded.templated)
    }

    @Test("expands the templated media link")
    func expandsMediaLink() throws {
        let links = try resolveHome(try Fixture.decode(Home.self, "home"))
        let expanded = links.media.expand(["id": "01JX8Z5K4M6Q2R7T9V1W3Y5A7M"])

        #expect(expanded.href == "/media/01JX8Z5K4M6Q2R7T9V1W3Y5A7M")
        #expect(expanded.rel == "media")
        #expect(expanded.httpMethod == "GET")
        #expect(!expanded.templated)
    }

    @Test("escapes placeholder values as path segments")
    func escapesPlaceholderValues() throws {
        let links = try resolveHome(try Fixture.decode(Home.self, "home"))
        let expanded = links.artwork.expand(["id": "a/b c"])

        #expect(expanded.href == "/artworks/a%2Fb%20c")
    }

    @Test("appends non-empty query parameters")
    func appendsQueryParameters() throws {
        let links = try resolveHome(try Fixture.decode(Home.self, "home"))
        let filtered = links.artworks.withQuery(["published": "true"])

        #expect(filtered.href == "/artworks?published=true")
        #expect(filtered.rel == "artworks")
        #expect(filtered.httpMethod == "GET")
    }

    @Test("skips empty query values")
    func skipsEmptyQueryValues() throws {
        let links = try resolveHome(try Fixture.decode(Home.self, "home"))

        let mixed = links.artworks.withQuery(["published": "", "categoryId": "animals"])
        #expect(mixed.href == "/artworks?categoryId=animals")

        let empty = links.artworks.withQuery(["published": ""])
        #expect(empty.href == "/artworks")
    }

    @Test("appends to an existing query with an ampersand")
    func appendsToExistingQuery() {
        let link = Link<ArtworkCollection>(
            href: "/artworks?limit=1",
            rel: "artworks",
            httpMethod: "GET"
        )
        let filtered = link.withQuery(["published": "true"])

        #expect(filtered.href == "/artworks?limit=1&published=true")
    }

    @Test("orders and encodes query names and values")
    func ordersAndEncodesQuery() throws {
        let links = try resolveHome(try Fixture.decode(Home.self, "home"))
        let filtered = links.artworks.withQuery(["q": "a b&c", "published": "true"])

        #expect(filtered.href == "/artworks?published=true&q=a%20b%26c")
    }

    @Test("chains expand and withQuery")
    func chainsExpandAndQuery() throws {
        let links = try resolveHome(try Fixture.decode(Home.self, "home"))
        let id = "01ARZ3NDEKTSV4RRFFQ69G5F02"

        let expandedFirst = links.artwork.expand(["id": id]).withQuery(["view": "full"])
        #expect(expandedFirst.href == "/artworks/\(id)?view=full")

        let queriedFirst = links.artwork.withQuery(["view": "full"]).expand(["id": id])
        #expect(queriedFirst.href == "/artworks/\(id)?view=full")
    }
}
