// swift-tools-version:5.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "MAPI",
    products: [
        // Products define the executables and libraries a package produces, and make them visible to other packages.
        .library(
            name: "MAPI",
            targets: ["MAPI"]),
        // Generates XCTest assertions from a parsed object's properties. For tests only.
        .library(
            name: "MAPITestSupport",
            targets: ["MAPITestSupport"]),
    ],
    dependencies: [
        .package(url: "https://github.com/hughbe/CodePages", from: "1.0.0"),
        .package(url: "https://github.com/hughbe/DataStream", from: "2.1.3"),
        .package(url: "https://github.com/hughbe/WindowsDataTypes", from: "1.2.0"),
        .package(url: "https://github.com/hughbe/CompressedRtf", from: "1.3.1"),
        .package(url: "https://github.com/hughbe/MimeReader", from: "1.2.1"),
    ],
    targets: [
        // Targets are the basic building blocks of a package. A target can define a module or a test suite.
        // Targets can depend on other targets in this package, and on products in packages this package depends on.
        .target(
            name: "MAPI",
            dependencies: ["CodePages", "DataStream", "WindowsDataTypes", "CompressedRtf", "MimeReader"]),
        .target(
            name: "MAPITestSupport",
            dependencies: ["MAPI", "DataStream", "WindowsDataTypes"]),
        .testTarget(
            name: "MAPITests",
            dependencies: ["MAPI", "CodePages", "CompressedRtf", "MimeReader"]),
    ]
)
