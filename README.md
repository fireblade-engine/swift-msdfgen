# swift-msdfgen

[![license](https://img.shields.io/badge/license-MIT-brightgreen.svg)](LICENSE)
[![release](https://img.shields.io/github/v/release/fireblade-engine/swift-msdfgen)](https://github.com/fireblade-engine/swift-msdfgen/releases/latest)
[![build](https://github.com/fireblade-engine/swift-msdfgen/actions/workflows/dependency.yml/badge.svg?branch=main)](https://github.com/fireblade-engine/swift-msdfgen/actions/workflows/dependency.yml)

[msdfgen](https://github.com/Chlumsky/msdfgen), a multi-channel signed distance field generator for fonts and shapes in C++, as a Swift package with prebuilt static libraries. Developed and maintained as part of the [Fireblade Game Engine project](https://github.com/fireblade-engine).

---

## Installation

swift-msdfgen requires Swift 6.2 or later and Swift Package Manager (SPM). It supports macOS, iOS, tvOS, and visionOS (arm64), Linux (x86_64), and Windows (x86_64). It builds on [swift-freetype](https://github.com/fireblade-engine/swift-freetype), which is pinned to an exact version and comes in automatically.

Add it to your `Package.swift`:

```swift
// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MyGame",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(url: "https://github.com/fireblade-engine/swift-msdfgen.git", from: "1.13.0")
    ],
    targets: [
        .executableTarget(
            name: "MyGame",
            dependencies: [.product(name: "MSDFGen", package: "swift-msdfgen")])
    ]
)
```

> [!IMPORTANT]
> Depend on a release, not on `main`: the prebuilt libraries are attached to releases only.

---

## Quickstart

The `MSDFGen` module exposes a small C bridge (`msdf_*`) over msdfgen, not its C++ API. It creates shapes and bitmaps, loads glyphs from a FreeType face of [swift-freetype](https://github.com/fireblade-engine/swift-freetype), and generates the distance field:

```swift
import MSDFGen

func firstValue() -> Float? {
    let shape = msdf_createShape()
    let bitmap = msdf_createBitmap(32, 32, MSDF_Y_UPWARD)
    defer {
        msdf_destroyBitmap(bitmap)
        msdf_destroyShape(shape)
    }
    msdf_normalizeShape(shape)
    msdf_generateMSDF(bitmap, shape, 1, 0, 0, 4)
    return msdf_getBitmapRow(bitmap, 0)?.pointee
}
```

The bridge is declared in `msdfgen_bridge.h`; the library itself is documented in the [msdfgen repository](https://github.com/Chlumsky/msdfgen).

---

## Versioning

Versions follow upstream: MAJOR.MINOR is the msdfgen version, and PATCH is the upstream patch × 100 plus the revision of this package. Each release names the exact upstream tag.

---

## Contributing

This project is maintained by [Christian Treffs](https://github.com/ctreffs). Report problems with the library itself [upstream](https://github.com/Chlumsky/msdfgen/issues), and problems with this package [here](https://github.com/fireblade-engine/swift-msdfgen/issues).

How to build, test, update, and release it: [dependency repo guide](https://github.com/fireblade-engine/shared-actions/blob/main/docs/dependency-repos.md).

---

## License

The code in this repository is licensed under the MIT License. See [LICENSE](LICENSE) for details.

The packaged library keeps its own license, which your product must also follow: msdfgen, MIT License, [LICENSES/MSDFGen.txt](LICENSES/MSDFGen.txt). FreeType, which msdfgen builds on, comes with swift-freetype and its own license.
