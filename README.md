# LMFlow Apple SDK (Swift Package Manager)

[![CI](https://github.com/lmflow-ai/lmflow-apple/actions/workflows/ci.yml/badge.svg)](https://github.com/lmflow-ai/lmflow-apple/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/tag/lmflow-ai/lmflow-apple?label=SwiftPM)](https://github.com/lmflow-ai/lmflow-apple/tags)
[![Platforms](https://img.shields.io/badge/platforms-iOS%2015%2B%20%7C%20macOS%2013%2B-informational.svg)](Package.swift)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

Official **Swift Package Manager** distribution for [LMFlow](https://github.com/lmflow-ai/lmflow).

This lightweight repository distributes the idiomatic Swift wrapper (`import LmFlow`) and points its `CLmFlow` binary target at the SHA-256 verified `CLmFlow.xcframework` archives hosted on [LMFlow GitHub Releases](https://github.com/lmflow-ai/lmflow/releases), covering:

- **iOS** (`arm64`, iOS 15.0+)
- **iOS Simulator** (`arm64`, iOS 15.0+)
- **macOS** (`arm64`, macOS 13.0+)

Each slice ships with full C/C++ SDK headers (`flow.h`, `flow.hpp`, `gpu_buffer.hpp`, `mat.hpp`, `plugin.h`, `plugin.hpp`) and Apple's `PrivacyInfo.xcprivacy` manifest.

## Installation

### `Package.swift`

Add `lmflow-apple` to your package dependencies:

```swift
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MyApp",
    platforms: [
        .iOS(.v15),
        .macOS(.v13),
    ],
    dependencies: [
        .package(url: "https://github.com/lmflow-ai/lmflow-apple.git", from: "0.10.0"),
    ],
    targets: [
        .target(
            name: "MyApp",
            dependencies: [
                .product(name: "LmFlow", package: "lmflow-apple"),
            ]
        ),
    ]
)
```

### Xcode

1. Open **File → Add Package Dependencies…**
2. Enter `https://github.com/lmflow-ai/lmflow-apple.git`
3. Select **Up to Next Major Version** from `0.10.0` and add the **`LmFlow`** library to your app target.

## Quick Start (Swift)

```swift
import LmFlow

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

On macOS, you can also dynamically verify and load Plugin ABI v3 shared libraries:

```swift
let info = try LmFlow.verifyPlugin(at: pluginURL)
try LmFlow.loadPlugin(at: pluginURL)
```

## C / Objective-C++ / C++ Headers

`CLmFlow.framework` exports only the frozen pure-C Core ABI v6 symbols (`lmflow_*`), avoiding C++ symbol collisions with companion frameworks (NCNN, llama.cpp, ONNX Runtime, OpenCV), while bundling built-in C++ kernels (`PassThroughKernel`, `ScaleKernel`, `Resize`, `GpuBufferFromHost`, `GpuBufferToHost`, etc.).

```cpp
#include <CLmFlow/flow.hpp>
#include <CLmFlow/gpu_buffer.hpp>
```

## Maintainers

Sync a new release from the main [lmflow-ai/lmflow](https://github.com/lmflow-ai/lmflow) repository:

```bash
./scripts/sync_swiftpm_package.sh \
  --version vX.Y.Z \
  --checksums-file SHA256SUMS.txt \
  --out-dir /path/to/lmflow-apple
```

Then tag `vX.Y.Z` on `main`.

## Source & Issues

Please file bug reports, feature requests, and pull requests in the main repository: [lmflow-ai/lmflow](https://github.com/lmflow-ai/lmflow).

## License

Licensed under the [Apache License, Version 2.0](LICENSE).
