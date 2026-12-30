# LamFlow Apple SDK (`CLamFlow.xcframework` + SwiftPM)

First-class Apple packaging for [LamFlow](https://github.com/lamflow/lamflow) ([Docs](https://lamflow.github.io/lamflow/) · [Studio](https://lamflow.github.io/studio/) · [Portal](https://lamflow.github.io/)) covering **iOS (`arm64`)**, **iOS Simulator (`arm64`)**, and **macOS (`arm64`)** in a single XCFramework with an idiomatic Swift wrapper and full C/C++ SDK headers.

> **Rebrand notice (v0.11.0 → v0.12.0):** The project has renamed from **LMFlow** to **LamFlow**. The currently published `v0.11.0` binary release continues to ship `LmFlow` / `CLmFlow` (`CLmFlow-v0.11.0.xcframework.zip`) so existing SwiftPM consumers and checksums stay valid. Starting with `v0.12.0`, this package switches to `import LamFlow` / `CLamFlow.xcframework` (already prepared in [`lamflow/apple/`](https://github.com/lamflow/lamflow/tree/main/lamflow/apple)).

## Quick Start (Swift Package Manager)

### Option 1: Swift Package Manager (Recommended)

Add the official [`lamflow/lamflow-apple`](https://github.com/lamflow/lamflow-apple) package in `Package.swift` or Xcode (**File → Add Package Dependencies…**):

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/lamflow/lamflow-apple.git", from: "0.11.0"),
]
```

### Option 2: Direct `.binaryTarget` from GitHub Releases

Reference the release XCFramework archive directly with its SHA-256 checksum from `SHA256SUMS.txt` (v0.11.0 uses `CLmFlow-v0.11.0.xcframework.zip`; v0.12.0+ uses `CLamFlow-<tag>.xcframework.zip`):

```swift
// Package.swift (v0.12.0+)
.binaryTarget(
    name: "CLamFlow",
    url: "https://github.com/lamflow/lamflow/releases/download/v0.12.0/CLamFlow-v0.12.0.xcframework.zip",
    checksum: "<sha256>"
)
```

### Option 3: Build Locally on macOS (from `lamflow/lamflow`)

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
import LmFlow // v0.11.0 (use `import LamFlow` on v0.12.0+)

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
```

For a complete real-device iOS camera app using `AVFoundation` + `CoreVideo` zero-copy frame adoption, built-in `ResizeKernel`, a custom Sobel/motion/thermal `CameraVisionKernel`, and zero-downtime live option controls in SwiftUI, see [`lamflow/examples/ios/avfoundation_vision`](https://github.com/lamflow/lamflow/tree/main/lamflow/examples/ios/avfoundation_vision).

## C / Objective-C++ / Custom Kernels

Drag the XCFramework into Xcode (Embed & Sign) and include the headers:

```cpp
// v0.12.0+ (v0.11.0 uses <CLmFlow/...>)
#include <CLamFlow/flow.hpp>
#include <CLamFlow/gpu_buffer.hpp>
```

All built-in C++ kernels (`PassThroughKernel`, `ScaleKernel`, `Resize`, `GpuBufferFromHost`, `GpuBufferToHost`, etc.) are linked into the framework while exporting only the pure C ABI, avoiding C++ symbol collisions with companion frameworks (NCNN, llama.cpp, ONNX Runtime, OpenCV).
