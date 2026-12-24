import Testing
@testable import StudioSDK

@Suite("Home")
struct HomeTests {
    @Test("resolves the home fixture into thirteen links")
    func resolvesHomeFixture() throws {
        let home: Home = try Fixture.decode(Home.self, "home")
        #expect(home.links.count == 13)

        let links = try resolveHome(home)

        expectLink(links.me, href: "/me", rel: "me", httpMethod: "GET")
        expectLink(links.categories, href: "/categories", rel: "categories", httpMethod: "GET")
        expectLink(links.artworks, href: "/artworks", rel: "artworks", httpMethod: "GET")
        expectLink(links.artwork, href: "/artworks/{id}", rel: "artwork", httpMethod: "GET", templated: true)
        expectLink(links.createArtwork, href: "/artworks", rel: "create-artwork", httpMethod: "POST")
        expectLink(links.media, href: "/media/{id}", rel: "media", httpMethod: "GET", templated: true)
        expectLink(links.createMedia, href: "/media", rel: "create-media", httpMethod: "POST")
        expectLink(links.releases, href: "/releases", rel: "releases", httpMethod: "GET")
        expectLink(links.release, href: "/releases/{id}", rel: "release", httpMethod: "GET", templated: true)
        expectLink(links.createRelease, href: "/releases", rel: "create-release", httpMethod: "POST")
        expectLink(links.testimonials, href: "/testimonials", rel: "testimonials", httpMethod: "GET")
        expectLink(links.testimonial, href: "/testimonials/{id}", rel: "testimonial", httpMethod: "GET", templated: true)
        expectLink(
            links.createTestimonial,
            href: "/testimonials",
            rel: "create-testimonial",
            httpMethod: "POST"
        )
    }

    @Test(arguments: [
        "me",
        "categories",
        "artworks",
        "artwork",
        "create-artwork",
        "media",
        "create-media",
        "releases",
        "release",
        "create-release",
        "testimonials",
        "testimonial",
        "create-testimonial",
    ])
    func resolveHomeFailsWhenLinkIsMissing(_ rel: String) throws {
        let home = try Fixture.home(removing: [rel])

        do {
            _ = try resolveHome(home)
            Issue.record("resolveHome should throw when \(rel) is missing")
        } catch let error as StudioError {
            #expect(error == .missingHomeLink(rel))
            #expect(error.errorDescription == "home document missing link \"\(rel)\"")
        } catch {
            Issue.record("unexpected error: \(error)")
        }
    }

    @Test("reports the first missing link in home order")
    func reportsFirstMissingLinkInHomeOrder() throws {
        let home = try Fixture.home(removing: ["categories", "me", "artworks"])

        do {
            _ = try resolveHome(home)
            Issue.record("resolveHome should throw")
        } catch let error as StudioError {
            #expect(error == .missingHomeLink("me"))
        } catch {
            Issue.record("unexpected error: \(error)")
        }
    }
}

private func expectLink<Result>(
    _ link: Link<Result>,
    href: String,
    rel: String,
    httpMethod: String,
    templated: Bool = false
) {
    #expect(link.href == href, "\(rel) href: \(link.href)")
    #expect(link.rel == rel, "\(rel) rel: \(link.rel)")
    #expect(link.httpMethod == httpMethod, "\(rel) httpMethod: \(link.httpMethod)")
    #expect(link.templated == templated, "\(rel) templated: \(link.templated)")
}

private func expectLink(
    _ link: WireLink,
    href: String,
    rel: String,
    httpMethod: String,
    templated: Bool = false
) {
    #expect(link.href == href, "\(rel) href: \(link.href)")
    #expect(link.rel == rel, "\(rel) rel: \(link.rel)")
    #expect(link.httpMethod == httpMethod, "\(rel) httpMethod: \(link.httpMethod)")
    #expect(link.templated == templated, "\(rel) templated: \(link.templated)")
}
