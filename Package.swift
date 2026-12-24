// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "paula-diniz-studio-sdk-swift-lib",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "StudioSDK", targets: ["StudioSDK"]),
    ],
    targets: [
        .target(name: "StudioSDK"),
        .testTarget(
            name: "StudioSDKTests",
            dependencies: ["StudioSDK"],
            resources: [.copy("Fixtures")]
        ),
    ],
    swiftLanguageModes: [.v6]
)
