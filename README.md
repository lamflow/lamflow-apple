# LamFlow Apple SDK (`CLamFlow.xcframework` + SwiftPM)

First-class Apple packaging for LamFlow covering **iOS (`arm64`)**, **iOS Simulator (`arm64`)**, and **macOS (`arm64`)** in a single `CLamFlow.xcframework` with an idiomatic Swift wrapper (`import LamFlow`) and full C/C++ SDK headers (`#include <CLamFlow/flow.h>`, `#include <CLamFlow/flow.hpp>`, `#include <CLamFlow/gpu_buffer.hpp>`).

## Quick Start (Swift Package Manager)

### Option 1: Swift Package Manager (Recommended)

Add the official [`lamflow/lamflow-apple`](https://github.com/lamflow/lamflow-apple) package in `Package.swift` or Xcode (**File → Add Package Dependencies…**):

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/lamflow/lamflow-apple.git", from: "0.12.0"),
]
```

### Option 2: Direct `.binaryTarget` from GitHub Releases

Alternatively, reference `CLamFlow-<tag>.xcframework.zip` directly with its SHA-256 checksum from `SHA256SUMS.txt` (or use the `Package.swift` bundled inside `lamflow-<tag>-apple-swiftpm.zip`):

```swift
// Package.swift
.binaryTarget(
    name: "CLamFlow",
    url: "https://github.com/lamflow/lamflow/releases/download/v0.12.0/CLamFlow-v0.12.0.xcframework.zip",
    checksum: "<sha256>"
)
```

### Option 3: Build Locally on macOS

```bash
# Prerequisites: Xcode 15+, Rust toolchain with iOS/macOS targets, CMake
rustup target add aarch64-apple-ios aarch64-apple-ios-sim aarch64-apple-darwin

# Build CLamFlow.xcframework (ios-arm64 + ios-arm64-simulator + macos-arm64)
./scripts/build_apple_xcframework.sh --install-package-xcframework

# Run Swift unit & graph tests on macOS
swift test --package-path lamflow/apple
```

## Swift Example

```swift
import LamFlow

let graph = try Graph(yaml: """
input_ports: ["x"]
output_ports: ["y"]
nodes:
  - name: "scale"
    kernel: "ScaleKernel"
    input_ports: ["x"]
    output_ports: ["y"]
    options: { factor: 3 }
""")
let poller = try graph.addPoller("y")
try graph.start()

let input = try graph.input("x")
try input.send(try Packet(int64: 7, timestamp: 1))

// Zero-downtime live option update (merge-patch, replace, or scheduled effectiveTimestamp)
try graph.updateNodeOptions("scale", optionsJSON: #"{"factor": 5}"#)
try input.send(try Packet(int64: 7, timestamp: 2))
input.closeInput()
input.close()

while let pkt = try poller.next() {
    print("output =", try pkt.int64Value())
}
print("active scale options =", try graph.nodeOptions("scale"))
try graph.waitDone()

// Zero-copy adoption of an external buffer (e.g. locked CVPixelBuffer plane):
// let framePkt = try Packet(
//     adoptingBuffer: basePtr,
//     dtype: .u8,
//     shape: [height, width],
//     strides: [bytesPerRow, 1],
//     readOnly: true,
//     timestamp: ptsUs
// ) {
//     CVPixelBufferUnlockBaseAddress(pixelBuffer, .readOnly)
// }

// Dynamically verify & load a Plugin ABI v3 shared library (e.g. on macOS):
// let info = try LamFlow.verifyPlugin(at: pluginURL)
// try LamFlow.loadPlugin(at: pluginURL)
```

For a complete real-device iOS camera app using `AVFoundation` + `CoreVideo` zero-copy frame adoption, built-in `ResizeKernel`, a custom Sobel/motion/thermal `CameraVisionKernel`, and zero-downtime live option controls in SwiftUI, see [`lamflow/examples/ios/avfoundation_vision`](../examples/ios/avfoundation_vision).

## C / Objective-C++ / Custom Kernels

Drag `CLamFlow.xcframework` into Xcode (Embed & Sign) or depend on `CLamFlow`:

```cpp
#include <CLamFlow/flow.hpp>
#include <CLamFlow/gpu_buffer.hpp>
```

All built-in C++ kernels (`PassThroughKernel`, `ScaleKernel`, `Resize`, `GpuBufferFromHost`, `GpuBufferToHost`, etc.) are linked into `CLamFlow.framework` while exporting only the pure C ABI (`lamflow_*`), avoiding C++ symbol collisions with companion frameworks (NCNN, llama.cpp, ONNX Runtime, OpenCV).
