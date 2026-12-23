// swift-tools-version: 6.2
import PackageDescription

// BEGIN BINARIES (written by the shared-actions manifest writer; empty on main, filled at release tags)
#if os(macOS)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Apple", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.105/CMSDFGen_Apple.artifactbundle.zip", checksum: "8b7e5152128a7537327e45875f3c72c037824fd70166dadd6f0387e7d9c26224"),
]
#elseif os(Linux)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Linux", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.105/CMSDFGen_Linux.artifactbundle.zip", checksum: "cdb397c267e7dea14f753a2f66565d28aeae46426050209c3dc214a41bc70340"),
]
#elseif os(Windows)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Windows", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.105/CMSDFGen_Windows.artifactbundle.zip", checksum: "21d671a4374f50a656cc146b771ace536a5a5e9fff5af04b9b845611a468e170"),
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
    platforms: platforms.isEmpty ? nil : platforms, // SwiftPM rejects an empty list
    products: [.library(name: "MSDFGen", targets: ["MSDFGen"])],
    dependencies: [
        .package(url: "https://github.com/fireblade-engine/swift-freetype.git", exact: "2.15.2")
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
