// swift-tools-version: 6.2
import PackageDescription

// BEGIN BINARIES (written by the shared-actions manifest writer; empty on main, filled at release tags)
#if os(macOS)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Apple", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.104/CMSDFGen_Apple.artifactbundle.zip", checksum: "4484f9cec91dbc3c5f68d237025a78fd6b98e2300d89765d2214ff7232aba3ca"),
]
#elseif os(Linux)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Linux", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.104/CMSDFGen_Linux.artifactbundle.zip", checksum: "a324c9a29ca4f298becd03efc06e6c4da60de8845617e23f8ba16c112df94554"),
]
#elseif os(Windows)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Windows", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.104/CMSDFGen_Windows.artifactbundle.zip", checksum: "371506dc29a2aa70df3df0bdda2898f2d4f9d65fac369b405273af6946c0beaa"),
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
