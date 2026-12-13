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

/// NIDs, PST entry IDs and property tags can be compared, and used in sets and as dictionary keys.
final class PstIdentifierTests: XCTestCase {
    func testNIDsAreEqualWhenTheirValuesAre() {
        XCTAssertEqual(NID(rawValue: 0x200024), NID(rawValue: 0x200024))
        XCTAssertNotEqual(NID(rawValue: 0x200024), NID(rawValue: 0x200044))
        XCTAssertEqual(NID.SpecialInternal.messageStore, NID(rawValue: 0x21))
        // The same index with another type is another NID.
        XCTAssertNotEqual(NID(rawValue: 0x8022), NID(type: .hierarchyTable, nid: NID(rawValue: 0x8022)))
        XCTAssertEqual(NID(rawValue: 0x802D), NID(type: .hierarchyTable, nid: NID(rawValue: 0x8022)))
        // Types that aren't assigned all read as .unknown, but stay different NIDs.
        XCTAssertEqual(.unknown, NID(rawValue: 0x29).type)
        XCTAssertEqual(.unknown, NID(rawValue: 0x34).type)
        XCTAssertNotEqual(NID(rawValue: 0x29), NID(rawValue: 0x34))

        let set: Set<NID> = [NID(rawValue: 0x21), NID(rawValue: 0x122), NID(rawValue: 0x21)]
        XCTAssertEqual(2, set.count)
        XCTAssertEqual("store", [NID(rawValue: 0x21): "store"][NID.SpecialInternal.messageStore])
    }

    /// The misspelled name still compiles, and is the same type, in expressions and in switch patterns.
    @available(*, deprecated)
    func testTheMisspelledHierarchyTableNameStillWorks() {
        XCTAssertEqual(NIDType.hierarchyTable, NIDType.hierachyTable)
        XCTAssertEqual(0x0D, NIDType.hierachyTable.rawValue)
        switch NID(rawValue: 0x802D).type {
        case .hierachyTable:
            break
        default:
            XCTFail("0x802D is a hierarchy table's NID")
        }
    }

    func testPropertyTagsAreEqualWhenTheirIDsAndTypesAre() throws {
        func tag(_ id: UInt16, _ type: UInt16) throws -> PropertyTag {
            var bytes = Data()
            withUnsafeBytes(of: type.littleEndian) { bytes += $0 }
            withUnsafeBytes(of: id.littleEndian) { bytes += $0 }
            var dataStream = DataStream(bytes)
            return try PropertyTag(dataStream: &dataStream)
        }
        XCTAssertEqual(try tag(0x3001, 0x001F), try tag(0x3001, 0x001F))
        XCTAssertNotEqual(try tag(0x3001, 0x001F), try tag(0x3001, 0x001E))
        XCTAssertNotEqual(try tag(0x3001, 0x001F), try tag(0x3002, 0x001F))
        XCTAssertEqual(2, Set([try tag(0x3001, 0x001F), try tag(0x3001, 0x001F), try tag(0x0037, 0x001F)]).count)

        // Types that aren't known stay apart, and are written back as they were stored.
        XCTAssertEqual(.unknown, try tag(0x3001, 0x0099).type)
        XCTAssertNotEqual(try tag(0x3001, 0x0099), try tag(0x3001, 0x0098))
        var output = OutputDataStream()
        try tag(0x3001, 0x0099).write(to: &output)
        XCTAssertEqual(Data([0x99, 0x00, 0x01, 0x30]), Data(output.data))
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
