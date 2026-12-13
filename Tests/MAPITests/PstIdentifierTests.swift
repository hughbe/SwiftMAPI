//
//  PstIdentifierTests.swift
//
//
//  Created by Hugh Bellamy on 13/12/2026.
//

import DataStream
import Foundation
import MAPI
import WindowsDataTypes
import XCTest

/// NIDs and PST entry IDs can be compared, and used in sets and as dictionary keys.
final class PstIdentifierTests: XCTestCase {
    func testNIDsAreEqualWhenTheirValuesAre() {
        XCTAssertEqual(NID(rawValue: 0x200024), NID(rawValue: 0x200024))
        XCTAssertNotEqual(NID(rawValue: 0x200024), NID(rawValue: 0x200044))
        XCTAssertEqual(NID.SpecialInternal.messageStore, NID(rawValue: 0x21))
        // The same index with another type is another NID.
        XCTAssertNotEqual(NID(rawValue: 0x8022), NID(type: .hierachyTable, nid: NID(rawValue: 0x8022)))
        XCTAssertEqual(NID(rawValue: 0x802D), NID(type: .hierachyTable, nid: NID(rawValue: 0x8022)))
        // Types that aren't assigned all read as .unknown, but stay different NIDs.
        XCTAssertEqual(.unknown, NID(rawValue: 0x29).type)
        XCTAssertEqual(.unknown, NID(rawValue: 0x34).type)
        XCTAssertNotEqual(NID(rawValue: 0x29), NID(rawValue: 0x34))

        let set: Set<NID> = [NID(rawValue: 0x21), NID(rawValue: 0x122), NID(rawValue: 0x21)]
        XCTAssertEqual(2, set.count)
        XCTAssertEqual("store", [NID(rawValue: 0x21): "store"][NID.SpecialInternal.messageStore])
    }

    func testPstEntryIDsAreEqualWhenTheirFieldsAre() throws {
        func entryID(flags: UInt32, nid: UInt32) throws -> ENTRYID {
            var bytes = Data()
            withUnsafeBytes(of: flags.littleEndian) { bytes += $0 }
            bytes += Data([0x19, 0x0E, 0x2D, 0x0D, 0x67, 0x1B, 0x7E, 0x4E, 0x9C, 0x5C, 0xFB, 0x7D, 0x23, 0x0C, 0x36, 0x49])
            withUnsafeBytes(of: nid.littleEndian) { bytes += $0 }
            var dataStream = DataStream(bytes)
            return try ENTRYID(dataStream: &dataStream, size: bytes.count)
        }
        let a = try entryID(flags: 0, nid: 0x200024)
        XCTAssertEqual(a, try entryID(flags: 0, nid: 0x200024))
        XCTAssertNotEqual(a, try entryID(flags: 0, nid: 0x200044))
        var flagged = a
        flagged.rgbFlags = 1
        XCTAssertNotEqual(a, flagged)
        XCTAssertEqual(1, Set([a, a]).count)
    }
}
