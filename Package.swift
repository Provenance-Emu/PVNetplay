// swift-tools-version: 6.0
import Foundation
import PackageDescription

// The release workflow stamps this declaration on the tagged commit.
let binaryRelease: (version: String, checksums: [String: String])? = ("1.0.0", ["PVNetplay": "fef7d2f8c0c90da61f8d6f2c88c19d0957b664ecc4f80dc6e665caaa1404861f"])
let environment = ProcessInfo.processInfo.environment
let buildFromSource = binaryRelease == nil || environment["PV_BUILD_FROM_SOURCE"] != nil
let buildingRelease = environment["PV_XCFRAMEWORK_BUILD"] != nil

let binaryTargets: [Target] = binaryRelease.map { release in
    release.checksums.sorted { $0.key < $1.key }.map { module, checksum in
        .binaryTarget(
            name: module,
            url: "https://github.com/Provenance-Emu/PVNetplay/releases/download/\(release.version)/\(module).xcframework.zip",
            checksum: checksum
        )
    }
} ?? []

let package = Package(
    name: "PVNetplay",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .tvOS(.v17),
        .visionOS(.v1),
        .macCatalyst(.v17)
    ],
    products: [
        .library(name: "PVNetplay", type: buildingRelease && buildFromSource ? .dynamic : nil, targets: ["PVNetplay"])
    ],
    dependencies: [],
    targets: buildFromSource ? [
        .target(
            name: "PVNetplay",
            dependencies: [],
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
    ] + (buildingRelease ? [] : [
        .testTarget(
            name: "PVNetplayTests",
            dependencies: ["PVNetplay"]
        )
    ]) : binaryTargets
)
