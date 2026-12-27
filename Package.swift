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
            url: "https://github.com/lmflow-ai/lmflow/releases/download/v0.11.0/CLmFlow-v0.11.0.xcframework.zip",
            checksum: "debdac50f729496b2a29b1a7f439c8fb7f123c81884857c6f874d9c1a1b236d1"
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
