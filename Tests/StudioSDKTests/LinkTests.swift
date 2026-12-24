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
}
