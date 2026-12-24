import Foundation

public struct Home: Codable, Sendable, Equatable {
    public let links: [String: WireLink]
}

public struct HomeLinks: Sendable {
    public let me: WireLink
    public let categories: Link<CategoryCollection>
    public let artworks: Link<ArtworkCollection>
    public let artwork: Link<Artwork>
    public let createArtwork: WireLink
    public let media: Link<Media>
    public let createMedia: WireLink
    public let releases: WireLink
    public let release: WireLink
    public let createRelease: WireLink
    public let testimonials: WireLink
    public let testimonial: WireLink
    public let createTestimonial: WireLink
}

public func resolveHome(_ home: Home) throws -> HomeLinks {
    func require(_ name: String) throws -> WireLink {
        guard let link = home.links[name] else {
            throw StudioError.missingHomeLink(name)
        }
        return link
    }

    let me = try require("me")
    let categories = try require("categories")
    let artworks = try require("artworks")
    let artwork = try require("artwork")
    let createArtwork = try require("create-artwork")
    let media = try require("media")
    let createMedia = try require("create-media")
    let releases = try require("releases")
    let release = try require("release")
    let createRelease = try require("create-release")
    let testimonials = try require("testimonials")
    let testimonial = try require("testimonial")
    let createTestimonial = try require("create-testimonial")

    return HomeLinks(
        me: me,
        categories: Link(categories),
        artworks: Link(artworks),
        artwork: Link(artwork),
        createArtwork: createArtwork,
        media: Link(media),
        createMedia: createMedia,
        releases: releases,
        release: release,
        createRelease: createRelease,
        testimonials: testimonials,
        testimonial: testimonial,
        createTestimonial: createTestimonial
    )
}
