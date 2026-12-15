// swift-tools-version: 6.2
import PackageDescription

// BEGIN BINARIES (written by the shared-actions manifest writer; empty on main, filled at release tags)
let binaries: [Target] = []
// END BINARIES

// BEGIN PLATFORMS (written by the shared-actions manifest writer from its platforms.json; empty on main)
let platforms: [SupportedPlatform] = []
// END PLATFORMS

// MSDFGen is C++ and imports fonts through FreeType (swift-freetype; Scripts/build.env reads this pin).
let cxxRuntime: [LinkerSetting] = [
    .linkedLibrary("c++", .when(platforms: [.macOS, .iOS, .tvOS, .visionOS])),
    .linkedLibrary("stdc++", .when(platforms: [.linux]))
]

let package = Package(
    name: "swift-msdfgen",
    platforms: platforms.isEmpty ? nil : platforms, // SwiftPM rejects an empty list
    products: [.library(name: "MSDFGen", targets: ["MSDFGen"])],
    dependencies: [
        .package(url: "https://github.com/fireblade-engine/swift-freetype.git", exact: "2.15.1")
    ],
    targets: binaries + [
        .target(
            name: "MSDFGen",
            dependencies: binaries.map { .target(name: $0.name) } + [.product(name: "FreeType", package: "swift-freetype")],
            linkerSettings: cxxRuntime
        ),
        .testTarget(name: "MSDFGenTests", dependencies: ["MSDFGen"], linkerSettings: cxxRuntime)
    ],
    cxxLanguageStandard: .cxx20
)
