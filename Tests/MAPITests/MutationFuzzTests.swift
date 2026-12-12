//
//  MutationFuzzTests.swift
//
//
//  Mutation fuzzing: every top-level parser runs on many corrupted copies of the spec examples
//  in FuzzSeeds. Random bytes rarely get past a structure's first check; mutated valid data
//  reaches the deep fields, counts and nested structures. A parser may throw, but it must not
//  crash or hang.
//
//  The default run takes a few seconds. For a long run, set MAPI_FUZZ_ITERATIONS, for example
//  MAPI_FUZZ_ITERATIONS=2000 swift test --filter MutationFuzzTests (2,000 mutations of each
//  seed for each parser).
//

import DataStream
import Foundation
@testable import MAPI
import XCTest

final class MutationFuzzTests: XCTestCase {
    private static let interestingBytes: [UInt8] = [0x00, 0x01, 0x02, 0x03, 0x04, 0x7F, 0x80, 0xFE, 0xFF]
    private static let interestingWords: [UInt32] = [
        0, 1, 2, 3, 4, 0xFF, 0x100, 0x7FFF, 0x8000, 0xFFFF, 0x10000,
        0x7FFF_FFFF, 0x8000_0000, 0xFFFF_FFFE, 0xFFFF_FFFF
    ]

    private static func mutate(_ input: [UInt8], splicing other: [UInt8], using g: inout ParserHardeningTests.SeededGenerator) -> [UInt8] {
        var d = input
        for _ in 0..<Int.random(in: 1...4, using: &g) {
            switch Int.random(in: 0..<10, using: &g) {
            case 0 where !d.isEmpty:
                let i = Int.random(in: 0..<d.count, using: &g)
                d[i] ^= UInt8(1) << UInt8.random(in: 0...7, using: &g)
            case 1 where !d.isEmpty:
                d[Int.random(in: 0..<d.count, using: &g)] = interestingBytes.randomElement(using: &g)!
            case 2 where d.count >= 2:
                let i = Int.random(in: 0...(d.count - 2), using: &g)
                let w = UInt16(truncatingIfNeeded: interestingWords.randomElement(using: &g)!)
                d[i] = UInt8(w & 0xFF)
                d[i + 1] = UInt8(w >> 8)
            case 3 where d.count >= 4:
                let i = Int.random(in: 0...(d.count - 4), using: &g)
                let w = interestingWords.randomElement(using: &g)!
                for k in 0..<4 {
                    d[i + k] = UInt8((w >> (8 * UInt32(k))) & 0xFF)
                }
            case 4 where !d.isEmpty:
                d.removeLast(Int.random(in: 1...d.count, using: &g))
            case 5:
                d += (0..<Int.random(in: 1...16, using: &g)).map { _ in UInt8.random(in: 0...255, using: &g) }
            case 6 where d.count >= 2:
                let i = Int.random(in: 0..<d.count, using: &g)
                let n = Int.random(in: 1...min(16, d.count - i), using: &g)
                d.removeSubrange(i..<(i + n))
            case 7 where !d.isEmpty:
                let i = Int.random(in: 0..<d.count, using: &g)
                let n = Int.random(in: 1...min(32, d.count - i), using: &g)
                d.insert(contentsOf: d[i..<(i + n)], at: i)
            case 8 where !d.isEmpty:
                d[Int.random(in: 0..<d.count, using: &g)] = UInt8.random(in: 0...255, using: &g)
            case 9 where !d.isEmpty && !other.isEmpty:
                // Splice: the start of this input with the end of another.
                let i = Int.random(in: 0..<d.count, using: &g)
                let j = Int.random(in: 0..<other.count, using: &g)
                d = Array(d[..<i]) + Array(other[j...])
            default:
                break
            }
        }
        return d
    }

    func testParsersSurviveMutatedSpecExamples() {
        let iterations = ProcessInfo.processInfo.environment["MAPI_FUZZ_ITERATIONS"].flatMap(Int.init) ?? 25
        let seeds = FuzzSeeds.all
        var executions = 0
        for (index, (name, parse)) in ParserHardeningTests.parsers.enumerated() {
            var generator = ParserHardeningTests.SeededGenerator(state: 0xF022 &+ UInt64(index))
            for seed in seeds {
                // The unmutated seed too: a parser for a different structure must reject it cleanly.
                var stream = DataStream(seed)
                _ = try? parse(&stream)
                for _ in 0..<iterations {
                    let other = seeds.randomElement(using: &generator)!
                    let input = Self.mutate(seed, splicing: other, using: &generator)
                    var stream = DataStream(input)
                    _ = try? parse(&stream)
                    executions += 1
                }
            }
            _ = name
        }
        XCTAssertGreaterThan(executions, 0)
    }

    static var allTests = [
        ("testParsersSurviveMutatedSpecExamples", testParsersSurviveMutatedSpecExamples),
    ]
}
