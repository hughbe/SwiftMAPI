//
//  ArgumentHardeningTests.swift
//
//
//  Parsers that take a size or a position from their caller check it rather than trust it: these come from the data, so
//  a damaged file can make them anything. Each case here crashed before it was checked.
//

import DataStream
import Foundation
@testable import MAPI
import XCTest

final class ArgumentHardeningTests: XCTestCase {
    /// Sizes a damaged length field can give, for 32 bytes of data.
    private static let badSizes = [-1, Int.min, 33, 1_000, Int(Int32.max), Int(UInt32.max), Int.max]

    private static let sizedParsers: [(String, @Sendable (inout DataStream, Int) throws -> Void)] = [
        ("getEntryID", { _ = try getEntryID(dataStream: &$0, size: $1) }),
        ("AdditionalRenEntryIdsEx", { _ = try AdditionalRenEntryIdsEx(dataStream: &$0, size: $1) }),
        ("AddressBookEntryID", { _ = try AddressBookEntryID(dataStream: &$0, size: $1) }),
        ("ContactAddressEntryID", { _ = try ContactAddressEntryID(dataStream: &$0, size: $1) }),
        ("ConversationIndex", { _ = try ConversationIndex(dataStream: &$0, size: $1) }),
        ("EMSMDBEntryIdData", { _ = try EMSMDBEntryIdData(dataStream: &$0, size: $1) }),
        ("FolderEntryID", { _ = try FolderEntryID(dataStream: &$0, size: $1) }),
        ("GeneralEntryID", { _ = try GeneralEntryID(dataStream: &$0, size: $1) }),
        ("MessageEntryID", { _ = try MessageEntryID(dataStream: &$0, size: $1) }),
        ("MSPSTEntryIdData", { _ = try MSPSTEntryIdData(dataStream: &$0, size: $1) }),
        ("NNTPNewsgroupFolderEntryID", { _ = try NNTPNewsgroupFolderEntryID(dataStream: &$0, size: $1) }),
        ("OneOffEntryID", { _ = try OneOffEntryID(dataStream: &$0, size: $1) }),
        ("PSTPRXEntryIdData", { _ = try PSTPRXEntryIdData(dataStream: &$0, size: $1) }),
        ("StoreEntryID", { _ = try StoreEntryID(dataStream: &$0, size: $1) }),
        ("WrappedEntryId", { _ = try WrappedEntryId(dataStream: &$0, size: $1) }),
        ("XID", { _ = try XID(dataStream: &$0, size: $1) }),
    ]

    /// A size that is negative or bigger than the data throws. ConversationIndex used to allocate an array for it, so a huge size
    /// stopped the process.
    func testSizesOutsideTheDataThrow() {
        for (name, parse) in Self.sizedParsers {
            for size in Self.badSizes {
                var stream = DataStream([UInt8](repeating: 0xFF, count: 32))
                XCTAssertThrowsError(try parse(&stream, size), "\(name), size \(size)")
            }
        }
    }

    /// Reading at a size within the data still works.
    func testConversationIndexWithinTheData() throws {
        // A 22-byte header and one 5-byte response level.
        var bytes = [UInt8](repeating: 0, count: 27)
        bytes[0] = 0x01
        var stream = DataStream(bytes)
        let index = try ConversationIndex(dataStream: &stream, size: 27)
        XCTAssertEqual(1, index.responseLevels.count)
    }

    /// A string offset that overflows when added to the row set's position throws. It used to stop the process.
    func testCNTRLStringOffsetOverflowThrows() {
        // dwType and ulSize (4 bytes each), then ulString, the offset of the control's string from the row set.
        var bytes = [UInt8](repeating: 0, count: 12)
        bytes[8...11] = [0xFF, 0xFF, 0xFF, 0x7F]
        var stream = DataStream(bytes)
        XCTAssertThrowsError(try CNTRL(dataStream: &stream, rowSetBasePosition: Int.max))
    }
}
