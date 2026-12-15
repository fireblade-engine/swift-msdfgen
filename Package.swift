// swift-tools-version: 6.2
import PackageDescription

// BEGIN BINARIES (written by the shared-actions manifest writer; empty on main, filled at release tags)
#if os(macOS)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Apple", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.101/CMSDFGen_Apple.artifactbundle.zip", checksum: "539fcab98506e142f11bd2882e5995547087d882869755bb26c7cc6706dc1e53"),
]
#elseif os(Linux)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Linux", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.101/CMSDFGen_Linux.artifactbundle.zip", checksum: "6def8e01b23e29a53cf89d56503b2a6563b5b4b8bd3c92707119e439d0a0814d"),
]
#elseif os(Windows)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Windows", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.101/CMSDFGen_Windows.artifactbundle.zip", checksum: "e9e2fc7addd121522aaf5fc627263e35a84769a2126255ac81475dfb6057d00f"),
]
#else
let binaries: [Target] = []
#endif
// END BINARIES

// BEGIN PLATFORMS (written by the shared-actions manifest writer from its platforms.json; empty on main)
let platforms: [SupportedPlatform] = [.macOS("15.0"), .iOS("18.0"), .tvOS("26.0"), .visionOS("26.0")]
// END PLATFORMS

// MSDFGen is C++ and imports fonts through FreeType (swift-freetype; Scripts/build.env reads this pin).
let cxxRuntime: [LinkerSetting] = [
    .linkedLibrary("c++", .when(platforms: [.macOS, .iOS, .tvOS, .visionOS])),
    .linkedLibrary("stdc++", .when(platforms: [.linux]))
]

let package = Package(
    name: "swift-msdfgen",
    platforms: platforms,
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
