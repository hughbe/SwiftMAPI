// swift-tools-version:6.0
// Swift 6 and later build with this manifest, in the Swift 6 language mode. Swift 5.9 and 5.10 use Package.swift, which
// is the same apart from the language mode: keep the two in step.

import PackageDescription

let package = Package(
    name: "MAPI",
    products: [
        .library(name: "MAPI", targets: ["MAPI"]),
        // Generates XCTest assertions from a parsed object's properties. For tests only.
        .library(name: "MAPITestSupport", targets: ["MAPITestSupport"]),
    ],
    dependencies: [
        .package(url: "https://github.com/hughbe/CodePages", from: "1.0.2"),
        .package(url: "https://github.com/hughbe/DataStream", from: "2.1.3"),
        .package(url: "https://github.com/hughbe/WindowsDataTypes", from: "1.2.1"),
        .package(url: "https://github.com/hughbe/CompressedRtf", from: "1.3.3"),
        .package(url: "https://github.com/hughbe/MimeReader", from: "1.2.2"),
    ],
    targets: [
        .target(name: "MAPI", dependencies: ["CodePages", "DataStream", "WindowsDataTypes", "CompressedRtf", "MimeReader"]),
        .target(name: "MAPITestSupport", dependencies: ["MAPI", "DataStream", "WindowsDataTypes"]),
        .testTarget(name: "MAPITests", dependencies: ["MAPI", "MAPITestSupport", "CodePages", "CompressedRtf", "MimeReader"]),
    ],
    swiftLanguageModes: [.v6]
)
