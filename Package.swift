// swift-tools-version: 6.2
import PackageDescription

// BEGIN BINARIES (written by the shared-actions manifest writer; empty on main, filled at release tags)
#if os(macOS)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Apple", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.102/CMSDFGen_Apple.artifactbundle.zip", checksum: "283ec66ce02f31336f7a21af509486cefa6ea1203de6823d4c9bc7febfe3ed45"),
]
#elseif os(Linux)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Linux", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.102/CMSDFGen_Linux.artifactbundle.zip", checksum: "05a74e28686b8b128ec19aa2966edd247879d741e5d259cb642b5354f046a109"),
]
#elseif os(Windows)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Windows", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.102/CMSDFGen_Windows.artifactbundle.zip", checksum: "1da140f8c21b1e083ea4ecb459ec569e0006dab6acb89cd9a576afa6dcd86203"),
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
