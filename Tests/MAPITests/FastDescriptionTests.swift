//
//  FastDescriptionTests.swift
//
//
//  Created by Hugh Bellamy on 12/12/2026.
//

import DataStream
import Foundation
import XCTest
@testable import MAPI

/// Descriptions written directly give exactly the text the slower general ways gave: reflection for EntryIDs, Sequence.hexString for bytes, and Date.description for dates.
final class FastDescriptionTests: XCTestCase {
    /// What `print` and `debugPrint` give a struct with no description of its own: its fields from Mirror, each
    /// as `String(reflecting:)` gives it, after the type's name, qualified with its module for debugging.
    private func reflected(_ value: Any, qualified: Bool) -> String {
        let fields = Mirror(reflecting: value).children.map { "\($0.label!): \(String(reflecting: $0.value))" }
        let name = qualified ? String(reflecting: type(of: value)) : String(describing: type(of: value))
        return "\(name)(\(fields.joined(separator: ", ")))"
    }

    private var examples: [(name: String, bytes: [UInt8])] {
        let newsgroup: [UInt8] = EntryIDFixtures.concat(
            EntryIDFixtures.zeroFlags, EntryIDFixtures.storeProviderUid, [0x0C, 0x00], Array("comp.lang.swift".utf8),
            [0x00]
        )
        return EntryIDFixtures.all + [("newsgroup", newsgroup)]
    }

    func testDescriptionsMatchReflection() throws {
        var types = Set<String>()
        for (name, bytes) in examples {
            var dataStream = DataStream(bytes)
            let entryID = try getEntryID(dataStream: &dataStream, size: bytes.count)
            types.insert(String(describing: type(of: entryID)))

            XCTAssertEqual("\(entryID)", reflected(entryID, qualified: false), name)
            XCTAssertEqual(String(reflecting: entryID), reflected(entryID, qualified: true), name)
            // Inside another value, as reflection prints it.
            XCTAssertEqual(String(describing: Optional(entryID as Any)), "Optional(\(reflected(entryID, qualified: true)))", name)
        }

        XCTAssertEqual(types, ["GeneralEntryID", "AddressBookEntryID", "OneOffEntryID", "MessageEntryID", "ContactAddressEntryID",
                               "FolderEntryID", "NNTPNewsgroupFolderEntryID", "StoreEntryID", "WrappedEntryId"])
    }

    /// The hex text for bytes is what `Sequence.hexString` gives, for every length up to 300 and for slices.
    func testByteHexStringMatchesTheSequenceVersion() {
        var generator = SystemRandomNumberGenerator()
        for count in 0...300 {
            let bytes = (0..<count).map { _ in UInt8.random(in: 0...255, using: &generator) }
            XCTAssertEqual(byteHexString(Data(bytes)), bytes.hexString, "\(count)")
            let data = Data([0xAA, 0xBB] + bytes)
            XCTAssertEqual(byteHexString(data.dropFirst(2)), bytes.hexString, "slice \(count)")
        }
        XCTAssertEqual(byteHexString(Data((0...255).map(UInt8.init))), (0...255).map(UInt8.init).hexString)
    }

    /// The date text is `Date.description`'s, for whole seconds across 1601 to 9999 and for dates either side.
    func testDateDescriptionMatchesFoundation() {
        var generator = SystemRandomNumberGenerator()
        var intervals: [TimeInterval] = [
            -11_644_473_600, -11_644_473_601, 253_402_300_799, 253_402_300_800, 0, -1, 86_399, 86_400, 951_782_400,
            -12_219_292_800, 1_234_567_890.5, -0.5, 28.9999, 4_102_444_800, -2_208_988_800, 946_684_799,
        ]
        for _ in 0..<200_000 {
            intervals.append(TimeInterval(Int64.random(in: -11_700_000_000...253_500_000_000, using: &generator)))
        }
        // Around every day boundary of 1601, leap days, and centuries.
        for year in Swift.stride(from: 1601, through: 9999, by: 1) where year % 4 == 0 || year % 100 == 1 {
            let midnight = -11_644_473_600 + TimeInterval(year - 1601) * 31_556_952
            intervals += [midnight.rounded(.down), midnight.rounded(.down) - 1]
        }

        for interval in intervals {
            let date = Date(timeIntervalSince1970: interval)
            // On Linux, Foundation describes no date from the year 4001 on: macOS checks those.
            guard date.description != "<description unavailable>" else {
                continue
            }

            XCTAssertEqual(dateDescription(date), date.description, "\(interval)")
        }
    }
}
