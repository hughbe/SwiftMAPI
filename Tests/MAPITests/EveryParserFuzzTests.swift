//
//  EveryParserFuzzTests.swift
//
//
//  Every public parser in MAPI, called directly, on mutated spec examples and on random bytes, with the
//  arguments a damaged file can give it: sizes that are negative, zero, too small or past the end of the
//  data, and any property type. A parser may throw, but it must not crash or hang.
//
//  MutationFuzzTests reaches nested structures only through the top-level parsers that contain them;
//  this calls each one, so a structure is checked even where no spec example leads to it.
//
//  The list is `StructureParser.all`, which the fuzzer in Fuzz uses too: every
//  "public init(dataStream: inout DataStream...)" in Sources/MAPI.
//  testTheListHasEveryParser fails if one is added without being listed there.
//
//  The default run takes a few seconds. For a long run, set MAPI_FUZZ_ITERATIONS, for example
//  MAPI_FUZZ_ITERATIONS=2000 swift test --filter EveryParserFuzzTests.
//

import DataStream
import Foundation
@testable import MAPI
import MAPITestSupport
import XCTest

final class EveryParserFuzzTests: XCTestCase {
    typealias Generator = ParserHardeningTests.SeededGenerator

    static func arguments(for stream: DataStream, using g: inout Generator) -> StructureParser.Arguments {
        let remaining = stream.remainingCount
        let sizes = StructureParser.Arguments.sizes(remaining: remaining)
        return StructureParser.Arguments(
            size: Bool.random(using: &g) ? sizes.randomElement(using: &g)! : Int.random(in: -8 ... (remaining + 64), using: &g),
            word: [0, 1, 0x3006, 0x3008, 0x3009, 0x7FFF_FFFF, 0xFFFF_FFFF, UInt32.random(in: 0 ... UInt32.max, using: &g)].randomElement(using: &g)!,
            propertyType: StructureParser.Arguments.propertyTypes.randomElement(using: &g)!,
            contactType: ContactAddressEntryID.ContactAddressBookType(rawValue: UInt32.random(in: 0 ... 5, using: &g)) ?? .user)
    }

    func testEveryParserSurvivesDamagedInput() {
        let iterations = ProcessInfo.processInfo.environment["MAPI_FUZZ_ITERATIONS"].flatMap(Int.init) ?? 4
        let seeds = FuzzSeeds.all
        var executions = 0
        for (index, parser) in StructureParser.all.enumerated() {
            var generator = Generator(state: 0xE7E2 &+ UInt64(index))
            for seed in seeds {
                var stream = DataStream(seed)
                _ = try? parser.parse(&stream, Self.arguments(for: stream, using: &generator))
                for _ in 0..<iterations {
                    let other = seeds.randomElement(using: &generator)!
                    var mutated = DataStream(MutationFuzzTests.mutate(seed, splicing: other, using: &generator))
                    _ = try? parser.parse(&mutated, Self.arguments(for: mutated, using: &generator))
                    let random = (0..<Int.random(in: 0...96, using: &generator)).map { _ in UInt8.random(in: 0...255, using: &generator) }
                    var randomStream = DataStream(random)
                    _ = try? parser.parse(&randomStream, Self.arguments(for: randomStream, using: &generator))
                    executions += 2
                }
            }
        }
        XCTAssertGreaterThan(executions, 0)
    }

    /// `StructureParser.all` has a parser for every public "init(dataStream: inout DataStream...)" in Sources/MAPI.
    func testTheListHasEveryParser() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/MAPI")
        guard let enumerator = FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil) else {
            throw XCTSkip("Sources aren't available")
        }
        var count = 0
        for case let url as URL in enumerator where url.pathExtension == "swift" {
            let text = try String(contentsOf: url, encoding: .utf8)
            count += text.components(separatedBy: "public init(dataStream: inout DataStream").count - 1
        }
        // Each "standard" parser is listed twice, once for each value; getEntryID isn't an initializer.
        let listed = StructureParser.all.filter { !$0.name.hasSuffix("standard=false") && $0.name != "getEntryID" }.count
        XCTAssertEqual(count, listed, "A parser was added or removed: update StructureParser.all.")
    }
}
