import Testing
@testable import StudioSDK

@Suite("Fixtures")
struct ModelFixtureTests {
    @Test("decodes the fixed six categories in order")
    func decodesCategories() throws {
        let collection: CategoryCollection = try Fixture.decode(CategoryCollection.self, "categories")

        let ids = collection.categories.map { $0.id }
        #expect(ids == [
            "pets",
            "animals",
            "portraits",
            "murals",
            "other",
            "landscapes",
        ])
        #expect(collection.categories == [
            Category(
                id: "pets",
                slug: LocalizedText(ptBR: "pets", en: "pets"),
                name: LocalizedText(ptBR: "Pets", en: "Pets")
            ),
            Category(
                id: "animals",
                slug: LocalizedText(ptBR: "animais", en: "animals"),
                name: LocalizedText(ptBR: "Animais", en: "Animals")
            ),
            Category(
                id: "portraits",
                slug: LocalizedText(ptBR: "retratos", en: "portraits"),
                name: LocalizedText(ptBR: "Retratos", en: "Portraits")
            ),
            Category(
                id: "murals",
                slug: LocalizedText(ptBR: "murais", en: "murals"),
                name: LocalizedText(ptBR: "Murais", en: "Murals")
            ),
            Category(
                id: "other",
                slug: LocalizedText(ptBR: "outros", en: "other"),
                name: LocalizedText(ptBR: "Outros", en: "Other works")
            ),
            Category(
                id: "landscapes",
                slug: LocalizedText(ptBR: "paisagens", en: "landscapes"),
                name: LocalizedText(ptBR: "Paisagens", en: "Landscapes")
            ),
        ])
        #expect(collection.links.selfLink == WireLink(
            href: "/categories",
            rel: "self",
            httpMethod: "GET"
        ))
    }

    @Test("decodes every field of the artwork fixture")
    func decodesArtwork() throws {
        let artwork: Artwork = try Fixture.decode(Artwork.self, "artwork")

        #expect(artwork.id == "01JX8Z5K4M6Q2R7T9V1W3Y5A7B")
        #expect(artwork.version == 3)
        #expect(artwork.published)
        #expect(artwork.slug == LocalizedText(ptBR: "guardiao-da-floresta", en: "forest-guardian"))
        #expect(artwork.title == LocalizedText(ptBR: "Guardião da Floresta", en: "Forest Guardian"))
        #expect(artwork.year == 2024)
        #expect(artwork.medium == LocalizedText(ptBR: "óleo sobre tela", en: "oil on canvas"))
        #expect(artwork.dimensions == Dimensions(widthCm: 120, heightCm: 90, depthCm: nil))
        #expect(artwork.categoryId == "animals")
        #expect(artwork.description == LocalizedText(
            ptBR: "Uma onça observa a mata ao amanhecer.",
            en: "A jaguar watches the forest at dawn."
        ))
        #expect(artwork.images == [
            ArtworkImage(
                mediaId: "01JX8Z5K4M6Q2R7T9V1W3Y5A7D",
                role: .main,
                sortOrder: 0,
                altText: LocalizedText(
                    ptBR: "Pintura de uma onça entre folhas verdes.",
                    en: "Painting of a jaguar among green leaves."
                )
            ),
            ArtworkImage(
                mediaId: "01JX8Z5K4M6Q2R7T9V1W3Y5A7E",
                role: .detail,
                sortOrder: 1,
                altText: LocalizedText(
                    ptBR: "Detalhe do focinho da onça.",
                    en: "Close-up of the jaguar's muzzle."
                )
            ),
        ])
        #expect(artwork.sortOrder == 10)
        #expect(artwork.tags == ["availability": "available", "priority": "high"])
        #expect(artwork.exhibition == Exhibition(
            label: "Salão de Arte",
            text: LocalizedText(
                ptBR: "Exposto no Salão de Arte de 2024.",
                en: "Shown at the 2024 Art Salon."
            )
        ))
        #expect(artwork.note == LocalizedText(ptBR: "Série Mata.", en: "Forest series."))
        #expect(artwork.createdAt == "2026-11-01T09:00:00Z")
        #expect(artwork.updatedAt == "2026-11-09T12:00:00Z")
        #expect(artwork.createdBy == Actor(subject: "user_1", kind: .artist))
        #expect(artwork.updatedBy == Actor(subject: "user_1", kind: .artist))
        #expect(artwork.links.selfLink == WireLink(
            href: "/artworks/01JX8Z5K4M6Q2R7T9V1W3Y5A7B",
            rel: "self",
            httpMethod: "GET"
        ))
        #expect(artwork.links.update == WireLink(
            href: "/artworks/01JX8Z5K4M6Q2R7T9V1W3Y5A7B",
            rel: "update",
            httpMethod: "PATCH"
        ))
    }

    @Test("decodes the artwork collection and its draft")
    func decodesArtworks() throws {
        let collection: ArtworkCollection = try Fixture.decode(ArtworkCollection.self, "artworks")
        let artwork: Artwork = try Fixture.decode(Artwork.self, "artwork")

        #expect(collection.artworks.count == 2)
        #expect(collection.artworks[0] == artwork)
        #expect(collection.nextCursor == "eyJnc2kzcGsiOiJBUlRXT1JLIiwiZ3NpM3NrIjoiMDAwMDAwMDAxMCMwMUpYOFo1SzRNNlEyUjdUOVYxVzNZNUE3QiJ9")
        #expect(collection.links.selfLink == WireLink(
            href: "/artworks?limit=1",
            rel: "self",
            httpMethod: "GET"
        ))
        #expect(collection.links.next == WireLink(
            href: "/artworks?limit=1&cursor=eyJnc2kzcGsiOiJBUlRXT1JLIiwiZ3NpM3NrIjoiMDAwMDAwMDAxMCMwMUpYOFo1SzRNNlEyUjdUOVYxVzNZNUE3QiJ9",
            rel: "next",
            httpMethod: "GET"
        ))

        let draft = collection.artworks[1]
        #expect(draft.id == "01JX8Z5K4M6Q2R7T9V1W3Y5A7C")
        #expect(draft.version == 1)
        #expect(!draft.published)
        #expect(draft.slug == nil)
        #expect(draft.title == nil)
        #expect(draft.year == nil)
        #expect(draft.medium == nil)
        #expect(draft.dimensions == nil)
        #expect(draft.categoryId == nil)
        #expect(draft.description == nil)
        #expect(draft.images == [
            ArtworkImage(
                mediaId: "01JX8Z5K4M6Q2R7T9V1W3Y5A7F",
                role: .main,
                sortOrder: 0,
                altText: nil
            ),
        ])
        #expect(draft.sortOrder == 0)
        #expect(draft.tags.isEmpty)
        #expect(draft.exhibition == nil)
        #expect(draft.note == nil)
        #expect(draft.createdAt == "2026-11-09T12:00:00Z")
        #expect(draft.updatedAt == "2026-11-09T12:00:00Z")
        #expect(draft.createdBy == Actor(subject: "user_1", kind: .artist))
        #expect(draft.updatedBy == Actor(subject: "user_1", kind: .artist))
        #expect(draft.links.selfLink == WireLink(
            href: "/artworks/01JX8Z5K4M6Q2R7T9V1W3Y5A7C",
            rel: "self",
            httpMethod: "GET"
        ))
        #expect(draft.links.update == WireLink(
            href: "/artworks/01JX8Z5K4M6Q2R7T9V1W3Y5A7C",
            rel: "update",
            httpMethod: "PATCH"
        ))
    }

    @Test("decodes every field of the media fixture")
    func decodesMedia() throws {
        let media: Media = try Fixture.decode(Media.self, "media")

        #expect(media.id == "01JX8Z5K4M6Q2R7T9V1W3Y5A7M")
        #expect(media.fileHash == "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08")
        #expect(media.contentType == .jpeg)
        #expect(media.purpose == .artwork)
        #expect(media.status == .ready)
        #expect(media.width == 4000)
        #expect(media.height == 3000)
        #expect(media.dominantColor == "#3b4a2f")
        #expect(media.derivatives == [
            derivative(400, 300, .avif, "400.avif"),
            derivative(400, 300, .webp, "400.webp"),
            derivative(400, 300, .jpeg, "400.jpeg"),
            derivative(800, 600, .avif, "800.avif"),
            derivative(800, 600, .webp, "800.webp"),
            derivative(800, 600, .jpeg, "800.jpeg"),
            derivative(1600, 1200, .avif, "1600.avif"),
            derivative(1600, 1200, .webp, "1600.webp"),
            derivative(1600, 1200, .jpeg, "1600.jpeg"),
            derivative(2400, 1800, .avif, "2400.avif"),
            derivative(2400, 1800, .webp, "2400.webp"),
            derivative(2400, 1800, .jpeg, "2400.jpeg"),
        ])
        #expect(media.failureReason == nil)
        #expect(media.createdAt == "2026-11-10T08:00:00Z")
        #expect(media.updatedAt == "2026-11-10T08:00:05Z")
        #expect(media.links.selfLink == WireLink(
            href: "/media/01JX8Z5K4M6Q2R7T9V1W3Y5A7M",
            rel: "self",
            httpMethod: "GET"
        ))
    }

    @Test("decodes the narrow media fixture up to its master width")
    func decodesNarrowMedia() throws {
        let media: Media = try Fixture.decode(Media.self, "media-narrow")

        #expect(media.id == "01JX8Z5K4M6Q2R7T9V1W3Y5A7P")
        #expect(media.fileHash == "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08")
        #expect(media.contentType == .jpeg)
        #expect(media.purpose == .artwork)
        #expect(media.status == .ready)
        #expect(media.width == 600)
        #expect(media.height == 450)
        #expect(media.dominantColor == "#2b3a4a")
        #expect(media.derivatives == [
            derivative(400, 300, .avif, "400.avif", id: "01JX8Z5K4M6Q2R7T9V1W3Y5A7P", uploadId: "01JX8Z5K4M6Q2R7T9V1W3Y5A7Q"),
            derivative(400, 300, .webp, "400.webp", id: "01JX8Z5K4M6Q2R7T9V1W3Y5A7P", uploadId: "01JX8Z5K4M6Q2R7T9V1W3Y5A7Q"),
            derivative(400, 300, .jpeg, "400.jpeg", id: "01JX8Z5K4M6Q2R7T9V1W3Y5A7P", uploadId: "01JX8Z5K4M6Q2R7T9V1W3Y5A7Q"),
            derivative(600, 450, .avif, "600.avif", id: "01JX8Z5K4M6Q2R7T9V1W3Y5A7P", uploadId: "01JX8Z5K4M6Q2R7T9V1W3Y5A7Q"),
            derivative(600, 450, .webp, "600.webp", id: "01JX8Z5K4M6Q2R7T9V1W3Y5A7P", uploadId: "01JX8Z5K4M6Q2R7T9V1W3Y5A7Q"),
            derivative(600, 450, .jpeg, "600.jpeg", id: "01JX8Z5K4M6Q2R7T9V1W3Y5A7P", uploadId: "01JX8Z5K4M6Q2R7T9V1W3Y5A7Q"),
        ])
        #expect(media.failureReason == nil)
        #expect(media.createdAt == "2026-11-10T09:00:00Z")
        #expect(media.updatedAt == "2026-11-10T09:00:05Z")
        #expect(media.links.selfLink == WireLink(
            href: "/media/01JX8Z5K4M6Q2R7T9V1W3Y5A7P",
            rel: "self",
            httpMethod: "GET"
        ))
    }
}

private func derivative(
    _ width: Int,
    _ height: Int,
    _ format: DerivativeFormat,
    _ file: String,
    id: String = "01JX8Z5K4M6Q2R7T9V1W3Y5A7M",
    uploadId: String = "01JX8Z5K4M6Q2R7T9V1W3Y5A7N"
) -> MediaDerivative {
    MediaDerivative(
        width: width,
        height: height,
        format: format,
        key: "derivatives/\(id)/\(uploadId)/\(file)"
    )
}
