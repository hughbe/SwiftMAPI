import Foundation
import MAPI
import MAPITestSupport
import XCTest

final class EveryPropertyTests: XCTestCase {
    /// Has every property, with a value of the type each accessor asks for.
    private struct FullStorage: MessageStorage {
        func getProperty<T>(id: UInt16) -> T? { value() }
        func getProperty<T>(name: NamedProperty) -> T? { value() }

        private func value<T>() -> T? {
            let values: [Any] = [Int16(1), Int32(1), Int64(1), Float(1), Double(1), true, "1", Date(timeIntervalSince1970: 0), Data([1, 0, 0, 0]),
                                 ["1"], [Data([1])], [Int32(1)]]
            return values.lazy.compactMap { $0 as? T }.first
        }
    }

    func testReadsProperties() {
        var names = Set<String>()
        FullStorage().readEveryProperty { name, value in
            names.insert(name)
            XCTAssertFalse("\(value)".isEmpty, name)
        }
        XCTAssertTrue(names.isSuperset(of: ["subject", "body", "importance", "messageClass"]), "\(names.count)")
        XCTAssertGreaterThan(names.count, 1000)
    }

    /// Has every property, with one number as the value of each that asks for a number, a date or a flag.
    private struct NumberStorage: MessageStorage {
        let number: Int64
        func getProperty<T>(id: UInt16) -> T? { value() }
        func getProperty<T>(name: NamedProperty) -> T? { value() }

        private func value<T>() -> T? {
            let values: [Any] = [Int16(truncatingIfNeeded: number), Int32(truncatingIfNeeded: number), number, Float(bitPattern: UInt32(truncatingIfNeeded: number)),
                                 Double(bitPattern: UInt64(bitPattern: number)), number != 0, Date(timeIntervalSinceReferenceDate: Double(number) / 1e7),
                                 [Int32(truncatingIfNeeded: number)]]
            return values.lazy.compactMap { $0 as? T }.first
        }
    }

    /// A file can store any number in a property, including one that its accessor's type can't hold.
    func testReadsPropertiesWithAnyNumber() {
        for number: Int64 in [-1, 0, 0x7F, 0x80, 0xFF, 0x100, 0x7FFF, 0x8000, 0xFFFF, 0x1_0000, 0x7FFF_FFFF, 0x8000_0000, 0xFFFF_FFFF, .max, .min] {
            NumberStorage(number: number).readEveryProperty { name, value in
                XCTAssertFalse("\(value)".isEmpty, name)
            }
        }
        XCTAssertNil(NumberStorage(number: 0x100).ruleActionType)
        XCTAssertNil(NumberStorage(number: -1).ruleActionType)
        XCTAssertEqual(.move, NumberStorage(number: 1).ruleActionType)
    }

    /// `readEveryProperty` reads each property declared in a "public extension MessageStorage".
    func testReadsEveryPropertyDeclared() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
        let generated = try String(contentsOf: sources.appendingPathComponent("MAPITestSupport/EveryProperty.swift"), encoding: .utf8)
        let files = try XCTUnwrap(FileManager.default.enumerator(at: sources.appendingPathComponent("MAPI"), includingPropertiesForKeys: nil))
        var count = 0
        for case let url as URL in files where url.pathExtension == "swift" {
            var isInside = false
            for line in try String(contentsOf: url, encoding: .utf8).split(separator: "\n") {
                if line.hasPrefix("public extension MessageStorage {") {
                    isInside = true
                } else if line.hasPrefix("}") {
                    isInside = false
                } else if isInside, line.hasPrefix("    var "), let colon = line.firstIndex(of: ":") {
                    let name = line[line.index(line.startIndex, offsetBy: 8) ..< colon]
                    XCTAssertTrue(generated.contains("if let value = self.\(name) as Any?"),
                                  "\(name) isn't in EveryProperty.swift: run Scripts/generate-every-property.py")
                    count += 1
                }
            }
        }
        XCTAssertGreaterThan(count, 1000)
    }
}
