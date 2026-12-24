import Foundation

public struct WireLink: Codable, Sendable, Equatable {
    public let href: String
    public let rel: String
    public let httpMethod: String
    public let templated: Bool

    public init(href: String, rel: String, httpMethod: String, templated: Bool = false) {
        self.href = href
        self.rel = rel
        self.httpMethod = httpMethod
        self.templated = templated
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        href = try container.decode(String.self, forKey: .href)
        rel = try container.decode(String.self, forKey: .rel)
        httpMethod = try container.decode(String.self, forKey: .httpMethod)
        templated = try container.decodeIfPresent(Bool.self, forKey: .templated) ?? false
    }

    private enum CodingKeys: String, CodingKey {
        case href
        case rel
        case httpMethod
        case templated
    }
}

public struct Link<Result>: Sendable {
    public let href: String
    public let rel: String
    public let httpMethod: String
    public let templated: Bool

    public init(href: String, rel: String, httpMethod: String, templated: Bool = false) {
        self.href = href
        self.rel = rel
        self.httpMethod = httpMethod
        self.templated = templated
    }

    public init(_ wire: WireLink) {
        self.href = wire.href
        self.rel = wire.rel
        self.httpMethod = wire.httpMethod
        self.templated = wire.templated
    }

    public func expand(_ params: [String: String]) -> Link<Result> {
        var expandedHref = href
        for (name, value) in params {
            let escaped = value.addingPercentEncoding(withAllowedCharacters: .studioPathSegment) ?? value
            expandedHref = expandedHref.replacingOccurrences(of: "{\(name)}", with: escaped)
        }
        return Link(
            href: expandedHref,
            rel: rel,
            httpMethod: httpMethod,
            templated: false
        )
    }
}

private extension CharacterSet {
    static let studioPathSegment = CharacterSet(
        charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
    )
}
