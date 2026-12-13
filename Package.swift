// swift-tools-version: 6.2
import PackageDescription

// BEGIN BINARIES (written by the shared-actions manifest writer; empty on main, filled at release tags)
#if os(macOS)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Apple", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.0/CMSDFGen_Apple.artifactbundle.zip", checksum: "f05faf0d013832690753fb592b875b00fc2910542e495f1bc952d446d93d803f"),
]
#elseif os(Linux)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Linux", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.0/CMSDFGen_Linux.artifactbundle.zip", checksum: "351573560e06986bbc912bae05c82a25f1055e3e56fa5f81ceaadaa55a0ae7f2"),
]
#elseif os(Windows)
let binaries: [Target] = [
    .binaryTarget(name: "CMSDFGen_Windows", url: "https://github.com/fireblade-engine/swift-msdfgen/releases/download/1.13.0/CMSDFGen_Windows.artifactbundle.zip", checksum: "22105e7932cc5a68f5652533be8ddb7f286587295cb118c8ed1c64e89b21dc77"),
]
#else
let binaries: [Target] = []
#endif
// END BINARIES

// MSDFGen is C++ and imports fonts through FreeType (swift-freetype; Scripts/build.env reads this pin).
let cxxRuntime: [LinkerSetting] = [
    .linkedLibrary("c++", .when(platforms: [.macOS, .iOS, .tvOS, .visionOS])),
    .linkedLibrary("stdc++", .when(platforms: [.linux]))
]

let package = Package(
    name: "swift-msdfgen",
    platforms: [.macOS(.v15), .iOS(.v18), .tvOS(.v26), .visionOS(.v26)],
    products: [.library(name: "MSDFGen", targets: ["MSDFGen"])],
    dependencies: [
        .package(url: "https://github.com/fireblade-engine/swift-freetype.git", exact: "2.15.0")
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
