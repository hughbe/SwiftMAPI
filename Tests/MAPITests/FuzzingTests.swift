import Foundation
import MAPITestSupport
import XCTest

final class FuzzingTests: XCTestCase {
    func testRandomRepeats() {
        var first = FuzzRandom(seed: 1), second = FuzzRandom(seed: 1), other = FuzzRandom(seed: 2)
        XCTAssertEqual(first.next(), second.next())
        XCTAssertNotEqual(first.next(), other.next())
        for _ in 0 ..< 100 {
            XCTAssertTrue((0 ..< 3).contains(first.next(3)))
            XCTAssertTrue([4, 5].contains(first.pick([4, 5])))
        }
    }

    /// The same bytes give the same numbers, and a change to any of the first whole 8 bytes gives others.
    func testRandomOfBytes() {
        let bytes = Data((0 ..< 20).map { UInt8($0) })
        var first = FuzzRandom(hashing: bytes), same = FuzzRandom(hashing: Data([9] + bytes).dropFirst())
        let expected = first.next()
        XCTAssertEqual(expected, same.next())
        for index in 0 ..< 16 {
            var changed = bytes
            changed[index] ^= 1
            var other = FuzzRandom(hashing: changed)
            XCTAssertNotEqual(expected, other.next())
        }
        var empty = FuzzRandom(hashing: Data())
        XCTAssertEqual(250, (0 ..< 1000).filter { _ in empty.isOne(in: 4) }.count, accuracy: 60)
    }

    /// A change stays inside the buffer, whatever its size.
    func testChangeKeepsToItsBytes() {
        var random = FuzzRandom(seed: 1)
        for size in 0 ... 40 {
            for _ in 0 ..< 200 {
                var bytes = [UInt8](repeating: 0xAA, count: 64)
                let new = bytes.withUnsafeMutableBufferPointer { FuzzChange.change($0.baseAddress! + 8, size: size, maxSize: 48, random: &random) }
                XCTAssertTrue((0 ... 48).contains(new))
                XCTAssertEqual([UInt8](repeating: 0xAA, count: 8), Array(bytes[..<8]))
                XCTAssertEqual([UInt8](repeating: 0xAA, count: 56 - size), Array(bytes[(8 + size)...]))
            }
        }
    }

    func testInputsRepeat() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try Data(repeating: 1, count: 100).write(to: folder.appendingPathComponent("a.bin"))
        try Data(repeating: 2, count: 100).write(to: folder.appendingPathComponent("b.bin"))
        try Data(repeating: 3, count: 101).write(to: folder.appendingPathComponent("large.bin"))
        try Data().write(to: folder.appendingPathComponent("c.txt"))
        let fuzzer = RandomFuzzer(folder: folder, extensions: ["bin"], maximumSampleSize: 100, maximumSize: 200, seed: 7,
                                  mutate: { data, size, maxSize, _, change in change(data, size, maxSize) },
                                  crossOver: { data, other, _ in data.prefix(50) + other.prefix(50) })
        XCTAssertEqual(["a.bin", "b.bin"], fuzzer.samples.map(\.lastPathComponent))
        var inputs = Set<Data>()
        for number: UInt64 in 0 ..< 50 {
            let input = try fuzzer.input(number).data
            XCTAssertEqual(input, try fuzzer.input(number).data)
            inputs.insert(input)
        }
        XCTAssertGreaterThan(inputs.count, 30)
        XCTAssertTrue(inputs.contains { $0.contains(1) && $0.contains(2) && $0.count == 100 })
    }
}
