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
            url: "https://github.com/lmflow-ai/lmflow/releases/download/v0.9.0/CLmFlow-v0.9.0.xcframework.zip",
            checksum: "1828000b95819de3aa07d0790e36a73aa44fa7705b4b0f670cc7c2db6b9ca758"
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
