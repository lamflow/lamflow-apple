// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LmFlow",
    platforms: [
        .iOS(.v15),
        .macOS(.v13),
    ],
    products: [
        .library(
            name: "LmFlow",
            targets: ["LmFlow"]
        ),
    ],
    targets: [
        .binaryTarget(
            name: "CLmFlow",
            url: "https://github.com/lmflow-ai/lmflow/releases/download/v0.10.0/CLmFlow-v0.10.0.xcframework.zip",
            checksum: "c577ea9e4adaf4f01826ab37b114c96f37a9b5b6871834b6a25e4267166d171a"
        ),
        .target(
            name: "LmFlow",
            dependencies: ["CLmFlow"],
            path: "Sources/LmFlow"
        ),
        .testTarget(
            name: "LmFlowTests",
            dependencies: ["LmFlow"],
            path: "Tests/LmFlowTests"
        ),
    ]
)
