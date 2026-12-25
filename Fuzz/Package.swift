// swift-tools-version:6.0

import PackageDescription

// The fuzzer needs a Swift with libFuzzer, which Xcode's doesn't have: Swift on Linux, or a swift.org toolchain
// on macOS. See README.md.
let package = Package(
    name: "MAPIFuzz",
    dependencies: [
        .package(name: "MAPI", path: ".."),
        .package(url: "https://github.com/hughbe/CodePages", from: "1.0.2"),
        .package(url: "https://github.com/hughbe/CompressedRtf", from: "1.3.3"),
        .package(url: "https://github.com/hughbe/DataStream", from: "2.1.3"),
        .package(url: "https://github.com/hughbe/MimeReader", from: "1.2.10"),
        .package(url: "https://github.com/hughbe/WindowsDataTypes", from: "1.2.1"),
    ],
    targets: [
        // What the fuzzer does with an input. Built without libFuzzer so it can be tested.
        .target(
            name: "MAPIFuzzSupport",
            dependencies: [
                "MAPI", "CodePages", "CompressedRtf", "DataStream", "MimeReader", "WindowsDataTypes",
                .product(name: "MAPITestSupport", package: "MAPI"),
            ]),
        // The libFuzzer entry points. Build with -sanitize=fuzzer.
        .executableTarget(
            name: "MAPIFuzz",
            dependencies: ["MAPIFuzzSupport", .product(name: "MAPITestSupport", package: "MAPI")]),
        .testTarget(
            name: "MAPIFuzzSupportTests",
            dependencies: ["MAPIFuzzSupport"]),
    ],
    swiftLanguageModes: [.v6]
)
