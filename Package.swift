// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LamFlow",
    platforms: [
        .iOS(.v15),
        .macOS(.v13),
    ],
    products: [
        .library(
            name: "LamFlow",
            targets: ["LamFlow"]
        ),
    ],
    targets: [
        .binaryTarget(
            name: "CLamFlow",
            url: "https://github.com/lamflow/lamflow/releases/download/v0.12.0/CLamFlow-v0.12.0.xcframework.zip",
            checksum: "67521a32994c8e130dfc31cef3aef8e27097c9280e26632dbaa7875f4c4452cb"
        ),
        .target(
            name: "LamFlow",
            dependencies: ["CLamFlow"],
            path: "Sources/LamFlow"
        ),
        .testTarget(
            name: "LamFlowTests",
            dependencies: ["LamFlow"],
            path: "Tests/LamFlowTests"
        ),
    ]
)
