# paula-diniz-studio-sdk-swift-lib

Swift client for the Paula Diniz Studio API.

Library product and module `StudioSDK`. Requires iOS 17 or macOS 14. Foundation only, no third-party dependencies.

## Install

Add the package with Swift Package Manager, pinned to a tag:

```swift
dependencies: [
    .package(url: "https://github.com/joba-solutions/paula-diniz-studio-sdk-swift-lib", exact: "0.1.0")
]
```

Add `StudioSDK` to the target dependencies:

```swift
.target(name: "Studio", dependencies: ["StudioSDK"])
```

## Release

Merging to `main` computes the next version from the last tag and the commit messages, then pushes the tag. `#major` and `#minor` in the commit message select the increment; otherwise the patch increases. The tag is the published package, and a tag is never moved.

Consumers pin the tag exactly, as the install block shows.

## Use

```swift
import Foundation
import StudioSDK

// TokenSource supplies a Clerk access token for each request.
struct AccessTokenSource: TokenSource {
    func token() async throws -> String {
        "access-token"
    }
}

func loadCategories() async throws -> [Category] {
    guard let baseURL = URL(string: "https://api.example.com") else {
        throw URLError(.badURL)
    }
    let client = StudioClient(
        baseURL: baseURL,
        tokenSource: AccessTokenSource()
    )
    let links = try resolveHome(try await client.home())
    let collection = try await client.get(links.categories)
    return collection.categories
}
```

`resolveHome` requires all thirteen links the home promises: `me`, `categories`, `artworks`,
`artwork` (templated), `create-artwork`, `media` (templated), `create-media`, `releases`,
`release` (templated), `create-release`, `testimonials`, `testimonial` (templated), and
`create-testimonial`. It throws `StudioError.missingHomeLink` naming a dropped link.

`HomeLinks` carries typed links for the read surface this release consumes: `categories`,
`artworks`, `artwork`, and `media`. The other nine links stay as `WireLink` values.

## Artworks and media

`Artwork` is one work: its localized `slug`, `title`, `medium`, `description`, and `note`, its
`year`, `dimensions`, `categoryId`, `images`, `sortOrder`, `tags`, and `exhibition`, its `version`
and `published` state, its timestamps and actors, and its `self` and `update` links. Optional
fields are `nil` when the API omits them.

`ArtworkCollection` is one page of works, with `artworks`, `nextCursor`, and `self` and `next`
links. `CategoryCollection` is the fixed six categories in the API order. Each `Category` has an
`id`, a `slug`, and a `name`, where `slug` and `name` are each a `LocalizedText` with `ptBR` and
`en` values.

`Media` is one uploaded file: its `id`, `fileHash`, `contentType`, `purpose`, `status`, `width`,
`height`, `dominantColor`, `derivatives`, `failureReason`, timestamps, and `self` link. `width`,
`height`, and `dominantColor` arrive once the processor finishes, and `derivatives` is empty until
then. `MediaStatus` is `pending`, `processing`, `ready`, or `failed`. `MediaPurpose` is `artwork`
or `testimonial`.

`get` expands a templated link with the `params` values and decodes the result:

```swift
let artwork = try await client.get(links.artwork, params: ["id": artworkID])
let media = try await client.get(links.media, params: ["id": mediaID])
```

`Link.expand` returns a concrete link when the caller wants the expanded link first. Pass `query` to append non-empty query parameters, or call `Link.withQuery` before the request: `try await client.get(links.artworks, query: ["published": "true"])`.

## Client

`baseURL` is the API origin. Links carry only paths, and the client joins them to the base and
rejects a link pointing outside it before sending a request.

The client reads the bearer token from `TokenSource` for every request and sends it as
`Authorization: Bearer <token>`. It never logs the token. `get` follows only `GET` links and
throws `StudioError.unsupportedMethod` for any other method before sending a request. It decodes
the JSON body with `JSONDecoder`.

GET requests retry `429`, `500`, `502`, `503`, and `504` up to three attempts with exponential
backoff and jitter. No other failure retries, and a cancelled request never retries.

## Errors

A non-2xx response throws `ApiError` with the `status`, the decoded `ErrorResponse` when the body
is JSON, and the edge's `wwwAuthenticate` header. `ErrorResponse` carries `message` and optional
`errors` keyed by field.

`StudioError` reports a missing home link, a base URL that is not absolute HTTP or HTTPS, a link
that points outside the API base, or a link whose method is not `GET`.
