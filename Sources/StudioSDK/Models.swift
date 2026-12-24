import Foundation

public struct LocalizedText: Codable, Sendable, Equatable {
    public let ptBR: String
    public let en: String
}

public enum ImageRole: String, Codable, Sendable, Equatable {
    case main
    case detail
    case process
    case room
}

public struct Actor: Codable, Sendable, Equatable {
    public enum Kind: String, Codable, Sendable, Equatable {
        case artist
    }

    public let subject: String
    public let kind: Kind
}

public struct Dimensions: Codable, Sendable, Equatable {
    public let widthCm: Double
    public let heightCm: Double
    public let depthCm: Double?
}

public struct Exhibition: Codable, Sendable, Equatable {
    public let label: String
    public let text: LocalizedText
}

public struct ArtworkImage: Codable, Sendable, Equatable {
    public let mediaId: String
    public let role: ImageRole
    public let sortOrder: Int
    public let altText: LocalizedText?
}

public struct Artwork: Codable, Sendable, Equatable {
    public struct Links: Codable, Sendable, Equatable {
        public let selfLink: WireLink
        public let update: WireLink

        private enum CodingKeys: String, CodingKey {
            case selfLink = "self"
            case update
        }
    }

    public let id: String
    public let version: Int
    public let published: Bool
    public let slug: LocalizedText?
    public let title: LocalizedText?
    public let year: Int?
    public let medium: LocalizedText?
    public let dimensions: Dimensions?
    public let categoryId: String?
    public let description: LocalizedText?
    public let images: [ArtworkImage]
    public let sortOrder: Int
    public let tags: [String: String]
    public let exhibition: Exhibition?
    public let note: LocalizedText?
    public let createdAt: String
    public let updatedAt: String
    public let createdBy: Actor
    public let updatedBy: Actor
    public let links: Links
}

public struct ArtworkCollection: Codable, Sendable, Equatable {
    public struct Links: Codable, Sendable, Equatable {
        public let selfLink: WireLink
        public let next: WireLink?

        private enum CodingKeys: String, CodingKey {
            case selfLink = "self"
            case next
        }
    }

    public let artworks: [Artwork]
    public let nextCursor: String?
    public let links: Links
}

public struct Category: Codable, Sendable, Equatable {
    public let id: String
    public let slug: LocalizedText
    public let name: LocalizedText
}

public struct CategoryCollection: Codable, Sendable, Equatable {
    public struct Links: Codable, Sendable, Equatable {
        public let selfLink: WireLink

        private enum CodingKeys: String, CodingKey {
            case selfLink = "self"
        }
    }

    public let categories: [Category]
    public let links: Links
}

public enum MediaStatus: String, Codable, Sendable, Equatable {
    case pending
    case processing
    case ready
    case failed
}

public enum MediaPurpose: String, Codable, Sendable, Equatable {
    case artwork
    case testimonial
}

public enum MediaContentType: String, Codable, Sendable, Equatable {
    case jpeg = "image/jpeg"
    case png = "image/png"
    case webp = "image/webp"
    case heic = "image/heic"
    case heif = "image/heif"
}

public enum DerivativeFormat: String, Codable, Sendable, Equatable {
    case avif
    case webp
    case jpeg
}

public struct MediaDerivative: Codable, Sendable, Equatable {
    public let width: Int
    public let height: Int
    public let format: DerivativeFormat
    public let key: String
}

public struct Media: Codable, Sendable, Equatable {
    public struct Links: Codable, Sendable, Equatable {
        public let selfLink: WireLink

        private enum CodingKeys: String, CodingKey {
            case selfLink = "self"
        }
    }

    public let id: String
    public let fileHash: String
    public let contentType: MediaContentType
    public let purpose: MediaPurpose
    public let status: MediaStatus
    public let width: Int?
    public let height: Int?
    public let dominantColor: String?
    public let derivatives: [MediaDerivative]
    public let failureReason: String?
    public let createdAt: String
    public let updatedAt: String
    public let links: Links
}

public struct ErrorResponse: Codable, Sendable, Equatable {
    public let message: String
    public let errors: [String: String]?
}
