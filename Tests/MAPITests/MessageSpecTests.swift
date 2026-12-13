//
//  MessageSpecTests.swift
//
//  Checks the message, contact, address book template and sync structure parsers against the
//  examples in [MS-OXOMSG], [MS-OXOCNTC], [MS-OXOABKT], [MS-OXCMSG], [MS-OXCFXICS], [MS-OXOCFG]
//  and [MS-OXCSTOR], against vectors built from their field tables, and against values written by
//  Outlook.
//

import DataStream
import Foundation
import WindowsDataTypes
import XCTest
@testable import MAPI

final class MessageSpecTests: XCTestCase {
    /// Bytes from hex dump lines; spaces, dashes and line breaks are ignored.
    private func hexBytes(_ lines: String...) -> [UInt8] {
        let digits = lines.joined().filter { $0.isHexDigit }
        precondition(digits.count % 2 == 0)
        var bytes: [UInt8] = []
        var index = digits.startIndex
        while index < digits.endIndex {
            let next = digits.index(index, offsetBy: 2)
            bytes.append(UInt8(digits[index..<next], radix: 16)!)
            index = next
        }
        return bytes
    }

    private func le32(_ value: UInt32) -> [UInt8] {
        return [UInt8(value & 0xFF), UInt8((value >> 8) & 0xFF), UInt8((value >> 16) & 0xFF), UInt8(value >> 24)]
    }

    private func ansiZ(_ value: String) -> [UInt8] {
        return Array(value.utf8) + [0]
    }

    private func utf16Z(_ value: String) -> [UInt8] {
        return value.utf16.flatMap { [UInt8($0 & 0xFF), UInt8($0 >> 8)] } + [0, 0]
    }

    /// A One-Off EntryID ([MS-OXCDATA] 2.2.5.1) with ANSI strings.
    private func oneOffEntryID(_ displayName: String, _ addressType: String, _ emailAddress: String) -> [UInt8] {
        return [0, 0, 0, 0]
            + hexBytes("81 2B 1F A4 BE A3 10 19 9D 6E 00 DD 01 0F 54 02")
            + [0, 0, 0, 0]
            + ansiZ(displayName) + ansiZ(addressType) + ansiZ(emailAddress)
    }

    private func assertOneOff(_ entryID: EntryID?, _ displayName: String, _ addressType: String, _ emailAddress: String,
                              file: StaticString = #filePath, line: UInt = #line) {
        guard let oneOff = entryID as? OneOffEntryID else {
            XCTFail("Not a One-Off EntryID: \(String(describing: entryID))", file: file, line: line)
            return
        }
        XCTAssertEqual(OneOffEntryID.providerUid, oneOff.providerUid, file: file, line: line)
        XCTAssertEqual(displayName, oneOff.displayName, file: file, line: line)
        XCTAssertEqual(addressType, oneOff.addressType, file: file, line: line)
        XCTAssertEqual(emailAddress, oneOff.emailAddress, file: file, line: line)
    }

    private func utcYear(_ date: Date) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar.component(.year, from: date)
    }

    // MARK: - [MS-OXOMSG] 2.2.1.3 PidTagConversationIndex

    /// [MS-OXOMSG] 4.1: a 22-byte header with no response levels.
    func testConversationIndexSpecExample() throws {
        let bytes = hexBytes("01 c8 74 0b 0f 9c 35 2c", "02 17 93 af 43 a9 8b b4", "c1 bb ef 97 7d 4f")
        var dataStream = DataStream(bytes)
        let index = try ConversationIndex(dataStream: &dataStream, size: bytes.count)
        XCTAssertEqual(0x01, index.header.reserved)
        // Bits 55-16 of the FILETIME, as footnote <2> says Outlook and Exchange write them.
        XCTAssertEqual(FILETIME(dwLowDateTime: 0x0F9C_0000, dwHighDateTime: 0x01C8_740B).date, index.header.currentFileTime)
        XCTAssertEqual(2008, utcYear(index.header.currentFileTime))
        XCTAssertEqual(GUID(0x352C0217, 0x93AF, 0x43A9, 0x8B, 0xB4, 0xC1, 0xBB, 0xEF, 0x97, 0x7D, 0x4F), index.header.guid)
        XCTAssertEqual([], index.responseLevels)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    /// Written by Outlook (DFRWS 2009 Rodeo).
    func testConversationIndexFromOutlook() throws {
        let bytes = hexBytes("01 C9 FD 96 3E 5D AA AA 53 FC 77 95 43 EF A0 CB C4 00 61 6A 99 31")
        var dataStream = DataStream(bytes)
        let index = try ConversationIndex(dataStream: &dataStream, size: bytes.count)
        XCTAssertEqual(FILETIME(dwLowDateTime: 0x3E5D_0000, dwHighDateTime: 0x01C9_FD96).date, index.header.currentFileTime)
        XCTAssertEqual(2009, utcYear(index.header.currentFileTime))
        XCTAssertEqual(GUID(0xAAAA53FC, 0x7795, 0x43EF, 0xA0, 0xCB, 0xC4, 0x00, 0x61, 0x6A, 0x99, 0x31), index.header.guid)
        XCTAssertEqual(0, index.responseLevels.count)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    /// Written in 2020 with the section's own layout, bits 63-24 of the FILETIME, from an OST in
    /// PstReader's tests. The message was submitted at 16:50:57 UTC on 16 September 2020.
    func testConversationIndexWithTopBitsLayout() throws {
        let bytes = hexBytes("01 01 D6 8C 49 8C EA ED EE F7 80 F0 74 40 A4 55 E1 6F 5E 84 EE 2A")
        var dataStream = DataStream(bytes)
        let index = try ConversationIndex(dataStream: &dataStream, size: bytes.count)
        XCTAssertEqual(0x01, index.header.reserved)
        XCTAssertEqual(FILETIME(dwLowDateTime: 0x8C00_0000, dwHighDateTime: 0x01D6_8C49).date, index.header.currentFileTime)
        XCTAssertEqual(1_600_275_056.331_980, index.header.currentFileTime.timeIntervalSince1970, accuracy: 1e-6)
        XCTAssertEqual(GUID(0xEAEDEEF7, 0x80F0, 0x7440, 0xA455, 0xE16F5E84EE2A), index.header.guid)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    /// The two layouts are told apart by the first time byte, which is 0x01 in the top-bits layout
    /// for any date from 1829 to 2057 and is never 0x01 in the footnote layout for a date after 1831.
    func testConversationIndexLayoutsAgreeOnTheSameTime() throws {
        for filetime: UInt64 in [0x01C8_740B_0F00_0000, 0x01D6_8C49_8C00_0000, 0x01FF_FFFF_FF00_0000, 0x0102_0000_0000_0000] {
            let top = withUnsafeBytes(of: (filetime >> 24).bigEndian) { Array($0.suffix(5)) }
            let footnote = withUnsafeBytes(of: (filetime >> 16).bigEndian) { Array($0.suffix(5)) }
            let guid = [UInt8](repeating: 0, count: 16)
            var topStream = DataStream([0x01] + top + guid)
            var footnoteStream = DataStream([0x01] + footnote + guid)
            let expected = FILETIME(dwLowDateTime: UInt32(truncatingIfNeeded: filetime), dwHighDateTime: UInt32(filetime >> 32)).date
            XCTAssertEqual(expected, try ConversationIndex(dataStream: &topStream, size: 22).header.currentFileTime)
            XCTAssertEqual(expected, try ConversationIndex(dataStream: &footnoteStream, size: 22).header.currentFileTime)
        }
    }

    func testConversationIndexResponseLevels() throws {
        let bytes = hexBytes("01 c8 74 0b 0f 9c 35 2c", "02 17 93 af 43 a9 8b b4", "c1 bb ef 97 7d 4f")
            + hexBytes("80 00 12 34 AB")
            + hexBytes("7F FF FF FF 05")
        var dataStream = DataStream(bytes)
        let index = try ConversationIndex(dataStream: &dataStream, size: bytes.count)
        XCTAssertEqual(2, index.responseLevels.count)
        XCTAssertTrue(index.responseLevels[0].deltaCode)
        XCTAssertEqual(0x0000_1234, index.responseLevels[0].deltaTime)
        XCTAssertEqual(0xAB, index.responseLevels[0].random)
        XCTAssertEqual(0x0B, index.responseLevels[0].level)
        XCTAssertFalse(index.responseLevels[1].deltaCode)
        XCTAssertEqual(0x7FFF_FFFF, index.responseLevels[1].deltaTime)
        XCTAssertEqual(0x05, index.responseLevels[1].random)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    func testConversationIndexRejectsBadSizes() {
        let header = hexBytes("01 c8 74 0b 0f 9c 35 2c", "02 17 93 af 43 a9 8b b4", "c1 bb ef 97 7d 4f")
        // A partial response level.
        var partial = DataStream(header + [0x80, 0x00, 0x12])
        XCTAssertThrowsError(try ConversationIndex(dataStream: &partial, size: 25))
        // A size smaller than the header, with enough bytes in the stream to read one.
        var short = DataStream(header + header)
        XCTAssertThrowsError(try ConversationIndex(dataStream: &short, size: 16))
        // A 16-byte value isn't a conversation index.
        var sixteen = DataStream(Array(header.prefix(16)))
        XCTAssertThrowsError(try ConversationIndex(dataStream: &sixteen, size: 16))
        // Reserved must be 0x01.
        var reserved = DataStream([0x02] + header.dropFirst())
        XCTAssertThrowsError(try ConversationIndex(dataStream: &reserved, size: 22))
    }

    // MARK: - [MS-OXOMSG] 2.2.2.22 PidTagReportTag

    /// [MS-OXOMSG] 4.2.
    func testReportTagSpecExample() throws {
        let bytes = hexBytes(
            "50 43 44 46 45 42 30 39-00 01 00 02 00 00 00 00",
            "00 00 00 00 00 00 00 00-00 2e 00 00 00 00 00 00",
            "00 1a f8 62 55 f6 35 01-4f b0 20 ce 17 75 e8 64",
            "0b 01 00 61 2a 7b ab 49-f6 4e 4b 9c 52 db fb 5a",
            "53 aa 1c 00 00 00 f0 e7-c1 00 00 10 00 00 00 fd",
            "02 6f a5 55 15 2a 41 ab-1f 64 5d 1b da 0c 38 01",
            "00 00 00 00")
        XCTAssertEqual(100, bytes.count)
        var dataStream = DataStream(bytes)
        let tag = try ReportTag(dataStream: &dataStream)
        XCTAssertEqual("PCDFEB09", tag.cookie)
        XCTAssertEqual(0x0002_0001, tag.version)
        XCTAssertEqual(0, tag.storeEntryIdSize)
        XCTAssertNil(tag.storeEntryId)
        XCTAssertEqual(0, tag.folderEntryIdSize)
        XCTAssertNil(tag.folderEntryId)
        XCTAssertEqual(0, tag.messageEntryIdSize)
        XCTAssertNil(tag.messageEntryId)
        XCTAssertEqual(46, tag.searchFolderEntryIdSize)
        let searchFolder = try XCTUnwrap(tag.searchFolderEntryId)
        XCTAssertEqual(0, searchFolder.flags)
        XCTAssertEqual(GUID(0x5562F81A, 0x35F6, 0x4F01, 0xB0, 0x20, 0xCE, 0x17, 0x75, 0xE8, 0x64, 0x0B), searchFolder.providerUid)
        XCTAssertEqual(.privateFolder, searchFolder.folderType)
        XCTAssertEqual(GUID(0xAB7B2A61, 0xF649, 0x4B4E, 0x9C, 0x52, 0xDB, 0xFB, 0x5A, 0x53, 0xAA, 0x1C), searchFolder.databaseGuid)
        XCTAssertEqual(0, searchFolder.pad)
        XCTAssertEqual(16, tag.messageSearchKeySize)
        XCTAssertEqual(hexBytes("fd 02 6f a5 55 15 2a 41 ab 1f 64 5d 1b da 0c 38"), tag.messageSearchKey)
        // ANSITextSize counts the terminating null; the example's subject is empty.
        XCTAssertEqual(1, tag.ansiTextSize)
        XCTAssertEqual("", tag.ansiText)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    func testReportTagRejectsBadCookie() {
        var dataStream = DataStream(Array("PCDFEB10\0".utf8) + [UInt8](repeating: 0, count: 28))
        XCTAssertThrowsError(try ReportTag(dataStream: &dataStream))
    }

    /// A ReportTag with no entry IDs or search key, built from the [MS-OXOMSG] 2.2.2.22 field table.
    private func reportTagBytes(cookie: [UInt8] = Array("PCDFEB09".utf8) + [0], ansiText: [UInt8]) -> [UInt8] {
        // Version, then the sizes of StoreEntryId, FolderEntryId, MessageEntryId, SearchFolderEntryId and MessageSearchKey.
        return cookie + le32(0x0001_0001) + [UInt8](repeating: 0, count: 20) + le32(UInt32(ansiText.count)) + ansiText
    }

    /// Cookie is a nine-byte null-terminated string whose value is "PCDFEB09".
    func testReportTagCookieHasNoTerminator() throws {
        var dataStream = DataStream(reportTagBytes(ansiText: []))
        let tag = try ReportTag(dataStream: &dataStream)
        XCTAssertEqual("PCDFEB09", tag.cookie)
        XCTAssertEqual(0x0001_0001, tag.version)
        XCTAssertEqual(0, tag.ansiTextSize)
        XCTAssertNil(tag.ansiText)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    /// The ninth byte of Cookie is its null terminator.
    func testReportTagRejectsUnterminatedCookie() {
        var dataStream = DataStream(reportTagBytes(cookie: Array("PCDFEB09X".utf8), ansiText: []))
        XCTAssertThrowsError(try ReportTag(dataStream: &dataStream))
    }

    /// An empty subject is a lone terminator: present, and empty.
    func testReportTagEmptyANSIText() throws {
        var dataStream = DataStream(reportTagBytes(ansiText: [0]))
        let tag = try ReportTag(dataStream: &dataStream)
        XCTAssertEqual(1, tag.ansiTextSize)
        XCTAssertEqual("", tag.ansiText)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    /// The subject ends at its terminator, and every byte ANSITextSize counts is consumed.
    func testReportTagANSIText() throws {
        // 0xE9 is "é" in Windows-1252.
        var dataStream = DataStream(reportTagBytes(ansiText: Array("Caf".utf8) + [0xE9, 0]))
        let tag = try ReportTag(dataStream: &dataStream)
        XCTAssertEqual(5, tag.ansiTextSize)
        XCTAssertEqual("Caf\u{E9}", tag.ansiText)
        XCTAssertEqual(0, dataStream.remainingCount)

        // Without a terminator, the text is every byte ANSITextSize counts.
        var unterminated = DataStream(reportTagBytes(ansiText: Array("Hello".utf8)))
        XCTAssertEqual("Hello", try ReportTag(dataStream: &unterminated).ansiText)
    }

    // MARK: - [MS-OXOMSG] 2.2.1.74 PidLidVerbStream

    /// [MS-OXOMSG] 4.5: "Yes", "No" and "Maybe".
    func testVerbStreamSpecExample() throws {
        let bytes = hexBytes(
            "02 01 03 00 00 00 04 00-00 00 03 59 65 73 08 49",
            "50 4D 2E 4E 6F 74 65 00-03 59 65 73 00 00 00 00",
            "00 00 00 00 00 01 00 00-00 02 00 00 00 02 00 00",
            "00 01 00 00 00 FF FF FF-FF 04 00 00 00 02 4E 6F",
            "08 49 50 4D 2E 4E 6F 74-65 00 02 4E 6F 00 00 00",
            "00 00 00 00 00 00 01 00-00 00 02 00 00 00 02 00",
            "00 00 02 00 00 00 FF FF-FF FF 04 00 00 00 05 4D",
            "61 79 62 65 08 49 50 4D-2E 4E 6F 74 65 00 05 4D",
            "61 79 62 65 00 00 00 00-00 00 00 00 00 01 00 00",
            "00 02 00 00 00 02 00 00-00 03 00 00 00 FF FF FF",
            "FF 04 01 03 59 00 65 00-73 00 03 59 00 65 00 73",
            "00 02 4E 00 6F 00 02 4E-00 6F 00 05 4D 00 61 00",
            "79 00 62 00 65 00 05 4D-00 61 00 79 00 62 00 65",
            "00")
        XCTAssertEqual(0xD1, bytes.count)
        var dataStream = DataStream(bytes)
        let stream = try VerbStream(dataStream: &dataStream)
        XCTAssertEqual(0x0102, stream.version)
        XCTAssertEqual(3, stream.count)
        XCTAssertEqual(0x0104, stream.version2)
        XCTAssertEqual(0, dataStream.remainingCount)

        let names = ["Yes", "No", "Maybe"]
        XCTAssertEqual(3, stream.voteOptions.count)
        for (offset, option) in stream.voteOptions.enumerated() {
            XCTAssertEqual(0x0000_0004, option.verbType)
            XCTAssertEqual(UInt8(names[offset].count), option.displayNameCount)
            XCTAssertEqual(names[offset], option.displayName)
            XCTAssertEqual(8, option.msgClsNameCount)
            XCTAssertEqual("IPM.Note", option.msgClsName)
            XCTAssertEqual(0, option.internal1StringCount)
            XCTAssertEqual("", option.internal1String)
            XCTAssertEqual(UInt8(names[offset].count), option.displayNameCountRepeat)
            XCTAssertEqual(names[offset], option.displayNameRepeat)
            XCTAssertEqual(0, option.internal2)
            XCTAssertEqual(0, option.internal3)
            XCTAssertFalse(option.fUseUSHeaders)
            XCTAssertEqual(0x0000_0001, option.internal4)
            XCTAssertEqual(.promptUser, option.sendBehavior)
            XCTAssertEqual(0x0000_0002, option.internal5)
            XCTAssertEqual(UInt32(offset + 1), option.id)
            XCTAssertEqual(0xFFFF_FFFF, option.internal6)
        }

        XCTAssertEqual(3, stream.voteOptionsExtras.count)
        for (offset, extra) in stream.voteOptionsExtras.enumerated() {
            XCTAssertEqual(UInt8(names[offset].count), extra.displayNameCount)
            XCTAssertEqual(names[offset], extra.displayName)
            XCTAssertEqual(UInt8(names[offset].count), extra.displayNameCountRepeat)
            XCTAssertEqual(names[offset], extra.displayNameRepeat)
        }
    }

    /// A single option with fUseUSHeaders set, automatic send and a four-byte ID.
    func testVerbStreamHandBuilt() throws {
        var bytes: [UInt8] = [0x02, 0x01] + le32(1)
        bytes += le32(4) + [2] + Array("Ok".utf8) + [8] + Array("IPM.Note".utf8) + [0] + [2] + Array("Ok".utf8)
        bytes += le32(0) + [0] + le32(1) + le32(1) + le32(1) + le32(2) + le32(0x0001_0203) + le32(0xFFFF_FFFF)
        bytes += [0x04, 0x01] + [2] + [0x4F, 0x00, 0x6B, 0x00] + [2] + [0x4F, 0x00, 0x6B, 0x00]
        var dataStream = DataStream(bytes)
        let stream = try VerbStream(dataStream: &dataStream)
        XCTAssertEqual(1, stream.count)
        XCTAssertEqual("Ok", stream.voteOptions[0].displayName)
        XCTAssertTrue(stream.voteOptions[0].fUseUSHeaders)
        XCTAssertEqual(.automaticallySend, stream.voteOptions[0].sendBehavior)
        XCTAssertEqual(0x0001_0203, stream.voteOptions[0].id)
        XCTAssertEqual(0xFFFF_FFFF, stream.voteOptions[0].internal6)
        XCTAssertEqual("Ok", stream.voteOptionsExtras[0].displayName)
        XCTAssertEqual("Ok", stream.voteOptionsExtras[0].displayNameRepeat)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    func testVerbStreamRejectsBadVersions() {
        var badVersion = DataStream([0x02, 0x02] + le32(0) + [0x04, 0x01])
        XCTAssertThrowsError(try VerbStream(dataStream: &badVersion))
        var badVersion2 = DataStream([0x02, 0x01] + le32(0) + [0x04, 0x02])
        XCTAssertThrowsError(try VerbStream(dataStream: &badVersion2))
        var empty = DataStream([0x02, 0x01] + le32(0) + [0x04, 0x01])
        XCTAssertNoThrow(try VerbStream(dataStream: &empty))
    }

    // MARK: - [MS-OXOCNTC] 2.2.1.7.1 PidLidBusinessCardDisplayDefinition

    /// Written by Outlook: 16 fields, one of them with a "Label" label to its right.
    func testBusinessCardDisplayDefinitionFromOutlook() throws {
        let bytes = hexBytes(
            "03 00 02 10 10 0c 05 01 00 ff 40 00 2b 00 00 00",
            "00 01 30 02 00 0a 00 fe ff 00 00 00 00 62 62 62",
            "00 16 3a 00 00 08 00 fe ff 00 00 00 00 62 62 62",
            "00 17 3a 00 00 08 00 fe ff 00 00 00 00 62 62 62",
            "00 18 3a 0e 01 08 00 00 00 00 00 00 00 62 62 62",
            "00 00 00 00 00 08 00 fe ff 00 00 00 00 62 62 62",
            "00 08 3a 00 00 08 00 fe ff 2a 8d d4 00 62 62 62",
            "00 84 80 00 00 08 00 fe ff 2a 8d d4 00 62 62 62",
            "00 1b 80 00 00 08 00 fe ff 00 00 00 00 62 62 62",
            "00 00 00 00 00 08 00 fe ff 00 00 00 00 62 62 62",
            "00 00 00 00 00 08 00 fe ff 00 00 00 00 62 62 62",
            "00 00 00 00 00 08 00 fe ff 00 00 00 00 62 62 62",
            "00 00 00 00 00 08 00 fe ff 00 00 00 00 62 62 62",
            "00 00 00 00 00 08 00 fe ff 00 00 00 00 62 62 62",
            "00 00 00 00 00 08 00 fe ff 00 00 00 00 62 62 62",
            "00 00 00 00 00 08 00 fe ff 00 00 00 00 62 62 62",
            "00 00 00 00 00 08 00 fe ff 00 00 00 00 62 62 62",
            "00 4c 00 61 00 62 00 65 00 6c 00 00 00")
        XCTAssertEqual(285, bytes.count)
        var dataStream = DataStream(bytes)
        let card = try BusinessCardDisplayDefinition(dataStream: &dataStream)
        XCTAssertEqual(3, card.majorVersion)
        XCTAssertEqual(0, card.minorVersion)
        XCTAssertEqual(.imageTopAligned, card.templateID)
        XCTAssertEqual(16, card.countOfFields)
        XCTAssertEqual(16, card.fieldInfoSize)
        XCTAssertEqual(12, card.extraInfoSize)
        XCTAssertEqual(.middleCenter, card.imageAlignment)
        XCTAssertEqual(1, card.imageSource)
        XCTAssertEqual(0x0040_FF00, card.backgroundColor)
        XCTAssertEqual(0x2B, card.imageArea)
        XCTAssertEqual(0, card.reserved)
        XCTAssertEqual(["Label"], card.extraInfo)
        XCTAssertEqual(0, dataStream.remainingCount)

        typealias Expected = (id: UInt16, text: UInt8, label: UInt8, size: UInt8, offset: UInt16, color: UInt32)
        var expected: [Expected] = [
            (0x3001, 0x02, 0x00, 10, 0xFFFE, 0x0000_0000),
            (0x3A16, 0x00, 0x00, 8, 0xFFFE, 0x0000_0000),
            (0x3A17, 0x00, 0x00, 8, 0xFFFE, 0x0000_0000),
            (0x3A18, 0x0E, 0x01, 8, 0x0000, 0x0000_0000),
            (0x0000, 0x00, 0x00, 8, 0xFFFE, 0x0000_0000),
            (0x3A08, 0x00, 0x00, 8, 0xFFFE, 0x00D4_8D2A),
            (0x8084, 0x00, 0x00, 8, 0xFFFE, 0x00D4_8D2A),
            (0x801B, 0x00, 0x00, 8, 0xFFFE, 0x0000_0000),
        ]
        expected += [Expected](repeating: (0x0000, 0x00, 0x00, 8, 0xFFFE, 0x0000_0000), count: 8)
        XCTAssertEqual(expected.count, card.fieldInfoN.count)
        for (field, want) in zip(card.fieldInfoN, expected) {
            XCTAssertEqual(want.id, field.textPropertyID)
            XCTAssertEqual(want.text, field.textFormat.rawValue)
            XCTAssertEqual(want.label, field.labelFormat.rawValue)
            XCTAssertEqual(want.size, field.fontSize)
            XCTAssertEqual(0, field.reserved)
            XCTAssertEqual(want.offset, field.labelOffset)
            XCTAssertEqual(want.color, field.valueFontColor)
            XCTAssertEqual(0x0062_6262, field.labelFontColor)
        }

        // The display name is bold; the department is bold, italic and underlined, with its label to the right.
        XCTAssertEqual([.bold], card.fieldInfoN[0].textFormat)
        XCTAssertEqual([.underline, .italic, .bold], card.fieldInfoN[3].textFormat)
        XCTAssertEqual([.toTheRight], card.fieldInfoN[3].labelFormat)
    }

    private func fieldInfo(id: UInt16, text: UInt8, label: UInt8, size: UInt8, offset: UInt16) -> [UInt8] {
        return [UInt8(id & 0xFF), UInt8(id >> 8), text, label, size, 0, UInt8(offset & 0xFF), UInt8(offset >> 8)]
            + le32(0x0011_2233) + le32(0x0044_5566)
    }

    /// Figures 1 and 2 number bits from the most significant.
    func testFieldInfoBits() throws {
        let cases: [(text: UInt8, textFormat: FieldInfo.TextFormat, label: UInt8, labelFormat: FieldInfo.LabelFormat)] = [
            (0x20, .centerAlign, 0x04, .rightToLeftReadingOrder),
            (0x10, .rightAlign, 0x02, .toTheLeft),
            (0x08, .underline, 0x01, .toTheRight),
            (0x04, .italic, 0x00, []),
            (0x02, .bold, 0x00, []),
            (0x01, .multiline, 0x00, []),
        ]
        for testCase in cases {
            var dataStream = DataStream(fieldInfo(id: 0x3001, text: testCase.text, label: testCase.label, size: 32, offset: 0xFFFE))
            let field = try FieldInfo(dataStream: &dataStream)
            XCTAssertEqual(0x3001, field.textPropertyID)
            XCTAssertEqual(testCase.textFormat, field.textFormat)
            XCTAssertEqual(testCase.labelFormat, field.labelFormat)
            XCTAssertEqual(32, field.fontSize)
            XCTAssertEqual(0, field.reserved)
            XCTAssertEqual(0xFFFE, field.labelOffset)
            XCTAssertEqual(0x0011_2233, field.valueFontColor)
            XCTAssertEqual(0x0044_5566, field.labelFontColor)
            XCTAssertEqual(0, dataStream.remainingCount)
        }
        XCTAssertEqual(0x3F, FieldInfo.TextFormat.all.rawValue)
        XCTAssertEqual(0x07, FieldInfo.LabelFormat.all.rawValue)
    }

    /// FontSize MUST be 3 to 32, or zero for an empty line.
    func testFieldInfoFontSize() throws {
        for size: UInt8 in [0, 3, 32] {
            var dataStream = DataStream(fieldInfo(id: 0, text: 0, label: 0, size: size, offset: 0xFFFE))
            XCTAssertEqual(size, try FieldInfo(dataStream: &dataStream).fontSize)
        }
        for size: UInt8 in [1, 2, 33, 0xFF] {
            var dataStream = DataStream(fieldInfo(id: 0, text: 0, label: 0, size: size, offset: 0xFFFE))
            XCTAssertThrowsError(try FieldInfo(dataStream: &dataStream))
        }
    }

    func testBusinessCardDisplayDefinitionHandBuilt() throws {
        let extraInfo = utf16Z("Work") + utf16Z("Mobile")
        var bytes: [UInt8] = [0x03, 0x01, 0x04, 0x02, 0x10, UInt8(extraInfo.count), 0x09, 0x00]
        bytes += le32(0x00FF_FFFF) + [50] + le32(0)
        bytes += fieldInfo(id: 0x3001, text: 0x22, label: 0x02, size: 12, offset: 0)
        bytes += fieldInfo(id: 0x3A1C, text: 0x00, label: 0x05, size: 0, offset: 10)
        bytes += extraInfo
        var dataStream = DataStream(bytes)
        let card = try BusinessCardDisplayDefinition(dataStream: &dataStream)
        XCTAssertEqual(3, card.majorVersion)
        XCTAssertEqual(1, card.minorVersion)
        XCTAssertEqual(.noImage, card.templateID)
        XCTAssertEqual(2, card.countOfFields)
        XCTAssertEqual(16, card.fieldInfoSize)
        XCTAssertEqual(UInt8(extraInfo.count), card.extraInfoSize)
        XCTAssertEqual(.bottomRight, card.imageAlignment)
        XCTAssertEqual(0, card.imageSource)
        XCTAssertEqual(0x00FF_FFFF, card.backgroundColor)
        XCTAssertEqual(50, card.imageArea)
        XCTAssertEqual(0, card.reserved)
        XCTAssertEqual(2, card.fieldInfoN.count)
        XCTAssertEqual([.centerAlign, .bold], card.fieldInfoN[0].textFormat)
        XCTAssertEqual([.toTheLeft], card.fieldInfoN[0].labelFormat)
        XCTAssertEqual(12, card.fieldInfoN[0].fontSize)
        XCTAssertEqual(0, card.fieldInfoN[0].labelOffset)
        XCTAssertEqual(0x3A1C, card.fieldInfoN[1].textPropertyID)
        XCTAssertEqual([.rightToLeftReadingOrder, .toTheRight], card.fieldInfoN[1].labelFormat)
        XCTAssertEqual(0, card.fieldInfoN[1].fontSize)
        XCTAssertEqual(10, card.fieldInfoN[1].labelOffset)
        XCTAssertEqual(["Work", "Mobile"], card.extraInfo)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    func testBusinessCardDisplayDefinitionExtraInfoStaysInsideItsSize() throws {
        // ExtraInfoSize covers "Wo" but not the terminator; the bytes after it must not be read as part of the label.
        var bytes: [UInt8] = [0x03, 0x00, 0x04, 0x00, 0x10, 0x04, 0x00, 0x00] + le32(0) + [0] + le32(0)
        bytes += [0x57, 0x00, 0x6F, 0x00] + [0x00, 0x00]
        var dataStream = DataStream(bytes)
        XCTAssertThrowsError(try BusinessCardDisplayDefinition(dataStream: &dataStream))

        // ExtraInfo is followed by other data, which is left unread.
        var trailing: [UInt8] = [0x03, 0x00, 0x04, 0x00, 0x10, 0x04, 0x00, 0x00] + le32(0) + [0] + le32(0)
        trailing += [0x41, 0x00, 0x00, 0x00] + [0xEE, 0xEE]
        var trailingStream = DataStream(trailing)
        let card = try BusinessCardDisplayDefinition(dataStream: &trailingStream)
        XCTAssertEqual(["A"], card.extraInfo)
        XCTAssertEqual(2, trailingStream.remainingCount)
    }

    func testBusinessCardDisplayDefinitionRejectsBadHeader() {
        let tail = le32(0) + [0] + le32(0)
        var version = DataStream([0x02, 0x00, 0x00, 0x00, 0x10, 0x00, 0x00, 0x00] + tail)
        XCTAssertThrowsError(try BusinessCardDisplayDefinition(dataStream: &version))
        var template = DataStream([0x03, 0x00, 0x06, 0x00, 0x10, 0x00, 0x00, 0x00] + tail)
        XCTAssertThrowsError(try BusinessCardDisplayDefinition(dataStream: &template))
        var fieldInfoSize = DataStream([0x03, 0x00, 0x00, 0x00, 0x0F, 0x00, 0x00, 0x00] + tail)
        XCTAssertThrowsError(try BusinessCardDisplayDefinition(dataStream: &fieldInfoSize))
        var alignment = DataStream([0x03, 0x00, 0x00, 0x00, 0x10, 0x00, 0x0A, 0x00] + tail)
        XCTAssertThrowsError(try BusinessCardDisplayDefinition(dataStream: &alignment))
    }

    // MARK: - [MS-OXOCNTC] 2.2.2.2.4 PidLidDistributionListStream

    func testDistributionListStream() throws {
        // A Wrapped EntryID (type 0: one-off) with a separate one-off, then a bare one-off without one.
        let first = oneOffEntryID("Bob", "SMTP", "bob@example.com")
        let wrapped = [0, 0, 0, 0] + hexBytes("C0 91 AD D3 51 9D CF 11 A4 A9 00 AA 00 47 FA A4") + [0x00] + first
        let second = oneOffEntryID("Ann", "SMTP", "ann@example.com")

        var bytes: [UInt8] = [0x01, 0x00, 0x00, 0x00] + le32(30_000) + le32(0x8000_0001) + le32(2)
        bytes += le32(UInt32(wrapped.count + second.count)) + le32(UInt32(first.count)) + le32(0)
        bytes += le32(UInt32(wrapped.count)) + wrapped + le32(UInt32(first.count)) + first + le32(0)
        bytes += le32(UInt32(second.count)) + second + le32(0) + le32(0)
        bytes += le32(0) + le32(0)
        var dataStream = DataStream(bytes)
        let list = try DistributionListStream(dataStream: &dataStream)
        XCTAssertEqual(1, list.streamVersion)
        XCTAssertEqual(0, list.reserved)
        XCTAssertEqual(30_000, list.buildVersion)
        XCTAssertEqual(0x8000_0001, list.distListStreamFlags.rawValue)
        XCTAssertTrue(list.distListStreamFlags.contains(.alwaysUseStream))
        XCTAssertEqual(2, list.countOfEntries)
        XCTAssertEqual(UInt32(wrapped.count + second.count), list.totalEntryIDSize)
        XCTAssertEqual(UInt32(first.count), list.totalOneOffSize)
        XCTAssertEqual(0, list.totalExtraSize)
        XCTAssertEqual(0, list.terminator1)
        XCTAssertEqual(0, list.terminator2)
        XCTAssertEqual(0, dataStream.remainingCount)

        XCTAssertEqual(2, list.distListMemberInfoArray.count)
        let member1 = list.distListMemberInfoArray[0]
        XCTAssertEqual(UInt32(wrapped.count), member1.entryIdSize)
        let wrappedEntryID = try XCTUnwrap(member1.entryIdData as? WrappedEntryId)
        XCTAssertEqual(0, wrappedEntryID.flags)
        XCTAssertEqual(WrappedEntryId.providerUid, wrappedEntryID.providerUid)
        XCTAssertEqual(0, wrappedEntryID.type)
        assertOneOff(wrappedEntryID.embeddedEntryID, "Bob", "SMTP", "bob@example.com")
        XCTAssertEqual(UInt32(first.count), member1.oneOffEntryIdSize)
        assertOneOff(member1.oneOffEntryIdData, "Bob", "SMTP", "bob@example.com")
        XCTAssertEqual(0, member1.extraMemberInfoSize)
        XCTAssertNil(member1.extraMemberInfo)

        let member2 = list.distListMemberInfoArray[1]
        XCTAssertEqual(UInt32(second.count), member2.entryIdSize)
        assertOneOff(member2.entryIdData, "Ann", "SMTP", "ann@example.com")
        XCTAssertEqual(0, member2.oneOffEntryIdSize)
        XCTAssertNil(member2.oneOffEntryIdData)
        XCTAssertEqual(0, member2.extraMemberInfoSize)
        XCTAssertNil(member2.extraMemberInfo)
    }

    /// Figure 3 puts Always Use Stream at bit 0, the most significant bit.
    func testDistributionListStreamFlags() {
        XCTAssertEqual(0x8000_0000, DistributionListStream.Flags.alwaysUseStream.rawValue)
        XCTAssertFalse(DistributionListStream.Flags(rawValue: 0x0000_0001).contains(.alwaysUseStream))
    }

    func testDistributionListStreamRejectsBadFields() {
        let header: (UInt16, UInt32, UInt32) -> [UInt8] = { version, extra, terminator in
            [UInt8(version & 0xFF), UInt8(version >> 8), 0, 0] + self.le32(0) + self.le32(0) + self.le32(0)
                + self.le32(0) + self.le32(0) + self.le32(extra) + self.le32(terminator) + self.le32(0)
        }
        var good = DataStream(header(1, 0, 0))
        XCTAssertNoThrow(try DistributionListStream(dataStream: &good))
        var version = DataStream(header(2, 0, 0))
        XCTAssertThrowsError(try DistributionListStream(dataStream: &version))
        var extra = DataStream(header(1, 1, 0))
        XCTAssertThrowsError(try DistributionListStream(dataStream: &extra))
        var terminator = DataStream(header(1, 0, 1))
        XCTAssertThrowsError(try DistributionListStream(dataStream: &terminator))

        // ExtraMemberInfoSize MUST be 0.
        let entry = oneOffEntryID("Bob", "SMTP", "bob@example.com")
        var member = DataStream(le32(UInt32(entry.count)) + entry + le32(0) + le32(1) + [0])
        XCTAssertThrowsError(try DistListMemberInfo(dataStream: &member))
    }

    // MARK: - [MS-OXOABKT] 2.2.2.1 Template Format

    /// [MS-OXOABKT] 4.1: the cc:Mail address creation template.
    func testTRowSetSpecExample() throws {
        let bytes = hexBytes(
            "01 00 00 00 07 00 00 00-00 00 00 00 00 00 00 00",
            "00 00 00 00 00 00 00 00-08 00 00 00 70 0d 00 00",
            "00 00 00 00 00 00 00 00-04 01 00 00 06 00 00 00",
            "64 00 00 00 0c 00 00 00-14 00 00 00 00 00 00 00",
            "00 00 00 00 00 00 00 00-00 00 00 00 0c 01 00 00",
            "6b 00 00 00 fa 00 00 00-0c 00 00 00 0c 00 00 00",
            "01 00 00 00 26 00 00 00-1e 00 01 30 00 01 00 00",
            "1b 01 00 00 06 00 00 00-64 00 00 00 23 00 00 00",
            "14 00 00 00 00 00 00 00-00 00 00 00 00 00 00 00",
            "00 00 00 00 1d 01 00 00-6b 00 00 00 fa 00 00 00",
            "23 00 00 00 0c 00 00 00-01 00 00 00 06 00 00 00",
            "1e 00 01 67 00 01 00 00-27 01 00 00 06 00 00 00",
            "64 00 00 00 3a 00 00 00-14 00 00 00 00 00 00 00",
            "00 00 00 00 00 00 00 00-00 00 00 00 29 01 00 00",
            "6b 00 00 00 fa 00 00 00-3a 00 00 00 0c 00 00 00",
            "01 00 00 00 06 00 00 00-1e 00 02 67 00 01 00 00",
            "37 01 00 00 47 65 6e 65-72 61 6c 00 26 44 69 73",
            "70 6c 61 79 20 6e 61 6d-65 3a 00 2a 00 26 4d 61",
            "69 6c 62 6f 78 3a 00 2a-00 26 50 6f 73 74 20 4f",
            "66 66 69 63 65 3a 00 2a-00")
        XCTAssertEqual(0x139, bytes.count)
        var dataStream = DataStream(bytes)
        let rowSet = try TRowSet(dataStream: &dataStream)
        XCTAssertEqual(1, rowSet.type)
        XCTAssertEqual(7, rowSet.cRows)
        // The rows end where the strings they point to begin.
        XCTAssertEqual(8 + 7 * 36, dataStream.position)
        XCTAssertEqual(0x104, dataStream.position)

        typealias Expected = (x: UInt32, dx: UInt32, y: UInt32, dy: UInt32, type: DisplayTableControlType, flags: Int32,
                              dwType: UInt32, ulSize: UInt32, ulString: UInt32, string: String)
        let expected: [Expected] = [
            (0x00, 0x00, 0x00, 0x00, .page, 0x0D70, 0x0000_0000, 0x000, 0x104, "General"),
            (0x06, 0x64, 0x0C, 0x14, .label, 0x0000, 0x0000_0000, 0x000, 0x10C, "&Display name:"),
            (0x6B, 0xFA, 0x0C, 0x0C, .edit, 0x0026, 0x3001_001E, 0x100, 0x11B, "*"),
            (0x06, 0x64, 0x23, 0x14, .label, 0x0000, 0x0000_0000, 0x000, 0x11D, "&Mailbox:"),
            (0x6B, 0xFA, 0x23, 0x0C, .edit, 0x0006, 0x6701_001E, 0x100, 0x127, "*"),
            (0x06, 0x64, 0x3A, 0x14, .label, 0x0000, 0x0000_0000, 0x000, 0x129, "&Post Office:"),
            (0x6B, 0xFA, 0x3A, 0x0C, .edit, 0x0006, 0x6702_001E, 0x100, 0x137, "*"),
        ]
        XCTAssertEqual(expected.count, rowSet.rows.count)
        for (row, want) in zip(rowSet.rows, expected) {
            XCTAssertEqual(want.x, row.xPos)
            XCTAssertEqual(want.dx, row.deltaX)
            XCTAssertEqual(want.y, row.yPos)
            XCTAssertEqual(want.dy, row.deltaY)
            XCTAssertEqual(want.type, row.controlType)
            XCTAssertEqual(want.flags, row.controlFlags.rawValue)
            XCTAssertEqual(want.dwType, row.controlStructure.dwType)
            XCTAssertEqual(want.ulSize, row.controlStructure.ulSize)
            XCTAssertEqual(want.ulString, row.controlStructure.ulString)
            XCTAssertEqual(want.string, row.controlStructure.string)
        }
        XCTAssertEqual([.editable, .required, .acceptDBCS], rowSet.rows[2].controlFlags)
        XCTAssertEqual([.editable, .required], rowSet.rows[4].controlFlags)
    }

    /// Offsets count from the start of the TRowSet, not the start of the stream.
    func testTRowSetOffsetsAreRelativeToTheRowSet() throws {
        var bytes: [UInt8] = [0xEE, 0xEE, 0xEE]
        bytes += le32(1) + le32(1)
        bytes += le32(1) + le32(2) + le32(3) + le32(4) + le32(0x0B) + le32(0x7F)
        bytes += le32(0x8009_101E) + le32(0) + le32(44) + ansiZ("*")
        var dataStream = DataStream(bytes)
        dataStream.position = 3
        let rowSet = try TRowSet(dataStream: &dataStream)
        XCTAssertEqual(1, rowSet.rows.count)
        let row = rowSet.rows[0]
        XCTAssertEqual(1, row.xPos)
        XCTAssertEqual(2, row.deltaX)
        XCTAssertEqual(3, row.yPos)
        XCTAssertEqual(4, row.deltaY)
        XCTAssertEqual(.multiValuedListBox, row.controlType)
        XCTAssertEqual(DisplayTableControlFlags.all, row.controlFlags)
        XCTAssertEqual(0x8009_101E, row.controlStructure.dwType)
        XCTAssertEqual(0, row.controlStructure.ulSize)
        XCTAssertEqual(44, row.controlStructure.ulString)
        XCTAssertEqual("*", row.controlStructure.string)
        XCTAssertEqual(3 + 44, dataStream.position)
    }

    func testTRowSetRejectsBadInput() {
        var type = DataStream(le32(2) + le32(0))
        XCTAssertThrowsError(try TRowSet(dataStream: &type))
        // ControlType 0x0D isn't defined.
        var control = DataStream(le32(1) + le32(1) + le32(0) + le32(0) + le32(0) + le32(0) + le32(0x0D) + le32(0)
            + le32(0) + le32(0) + le32(44) + ansiZ("x"))
        XCTAssertThrowsError(try TRowSet(dataStream: &control))
        // ulString points past the end.
        var offset = DataStream(le32(1) + le32(1) + le32(0) + le32(0) + le32(0) + le32(0) + le32(0) + le32(0)
            + le32(0) + le32(0) + le32(1_000))
        XCTAssertThrowsError(try TRowSet(dataStream: &offset))
    }

    // MARK: - [MS-OXCMSG] 2.2.1.59.1 PidLidContactLinkEntry

    /// Written by Outlook: one 63-byte Contact Address EntryID, with its own size and one byte of padding.
    func testContactLinkEntryFromOutlook() throws {
        let bytes = hexBytes(
            "01 00 00 00 44 00 00 00 3F 00 00 00 00 00 00 00",
            "FE 42 AA 0A 18 C7 1A 10 E8 85 0B 65 1C 24 00 00",
            "03 00 00 00 04 00 00 00 00 00 00 00 18 00 00 00",
            "00 00 00 00 49 0F 8D 4A EA 0B A7 4F 9D 5D 97 EE",
            "4A DD 22 1F 84 00 20 00 88 A1 E4 30")
        XCTAssertEqual(76, bytes.count)
        var dataStream = DataStream(bytes)
        let entry = try ContactLinkEntry(dataStream: &dataStream)
        XCTAssertEqual(1, entry.addrBookEntryIdCount)
        XCTAssertEqual(0x44, entry.fieldSize)
        XCTAssertEqual(1, entry.addrBookEntryIdData.count)
        let contact = try XCTUnwrap(entry.addrBookEntryIdData[0] as? ContactAddressEntryID)
        XCTAssertEqual(0, contact.flags)
        XCTAssertEqual(ContactAddressEntryID.providerUid, contact.providerUid)
        XCTAssertEqual(3, contact.version)
        // Outlook doesn't zero the padding byte.
        XCTAssertEqual([0x30], entry.padding)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    func testContactLinkEntryHandBuilt() throws {
        let first = oneOffEntryID("Bob", "SMTP", "bob@example.com")
        let second = oneOffEntryID("Ann", "SMTP", "ann@example.com")
        XCTAssertEqual(49, first.count)
        let firstPadding = [UInt8](repeating: 0, count: 3)

        // Every EntryID padded.
        let padded = le32(UInt32(first.count)) + first + firstPadding + le32(UInt32(second.count)) + second + firstPadding
        var dataStream = DataStream(le32(2) + le32(UInt32(padded.count)) + padded)
        let entry = try ContactLinkEntry(dataStream: &dataStream)
        XCTAssertEqual(2, entry.addrBookEntryIdCount)
        XCTAssertEqual(UInt32(padded.count), entry.fieldSize)
        XCTAssertEqual(2, entry.addrBookEntryIdData.count)
        assertOneOff(entry.addrBookEntryIdData[0], "Bob", "SMTP", "bob@example.com")
        assertOneOff(entry.addrBookEntryIdData[1], "Ann", "SMTP", "ann@example.com")
        XCTAssertEqual([0, 0, 0, 0, 0, 0], entry.padding)
        XCTAssertEqual(0, dataStream.remainingCount)

        // The last EntryID's padding left out.
        let unpadded = le32(UInt32(first.count)) + first + firstPadding + le32(UInt32(second.count)) + second
        var unpaddedStream = DataStream(le32(2) + le32(UInt32(unpadded.count)) + unpadded)
        let unpaddedEntry = try ContactLinkEntry(dataStream: &unpaddedStream)
        XCTAssertEqual(2, unpaddedEntry.addrBookEntryIdData.count)
        XCTAssertEqual([0, 0, 0], unpaddedEntry.padding)
        XCTAssertEqual(0, unpaddedStream.remainingCount)

        // No EntryIDs.
        var emptyStream = DataStream(le32(0) + le32(0))
        let empty = try ContactLinkEntry(dataStream: &emptyStream)
        XCTAssertEqual(0, empty.addrBookEntryIdData.count)
        XCTAssertEqual([], empty.padding)
    }

    func testContactLinkEntryRejectsWrongFieldSize() {
        let first = oneOffEntryID("Bob", "SMTP", "bob@example.com")
        let data = le32(UInt32(first.count)) + first + [0, 0, 0]
        var tooBig = DataStream(le32(1) + le32(UInt32(data.count + 4)) + data + [0, 0, 0, 0])
        XCTAssertThrowsError(try ContactLinkEntry(dataStream: &tooBig))
        var tooSmall = DataStream(le32(1) + le32(UInt32(data.count - 8)) + data)
        XCTAssertThrowsError(try ContactLinkEntry(dataStream: &tooSmall))
        var pastEnd = DataStream(le32(1) + le32(UInt32(data.count + 1)) + data)
        XCTAssertThrowsError(try ContactLinkEntry(dataStream: &pastEnd))
    }

    // MARK: - [MS-OXCFXICS] 2.2.2.2 XID and 2.2.2.3 PredecessorChangeList

    /// [MS-OXCFXICS] 4.6.1.
    func testPredecessorChangeListSpecExample() throws {
        let bytes = [22] + hexBytes("E0 B0 DC 75 B1 ED 1E 48 B5 CE EC 34 00 89 63 53") + hexBytes("00 8e 7a 74 08 0a")
        var dataStream = DataStream(bytes)
        let list = try PredecessorChangeList(dataStream: &dataStream)
        XCTAssertEqual(1, list.count)
        XCTAssertEqual(GUID(0x75DCB0E0, 0xEDB1, 0x481E, 0xB5, 0xCE, 0xEC, 0x34, 0x00, 0x89, 0x63, 0x53), list[0].namespaceGuid)
        XCTAssertEqual(hexBytes("00 8e 7a 74 08 0a"), list[0].localId)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    /// Written by Outlook (DFRWS 2009 Rodeo): XIDs of 20 and 17 bytes.
    func testPredecessorChangeListFromOutlook() throws {
        let bytes = hexBytes(
            "14 03 B0 C8 6F A6 3D 9E 4A AC 7E 44 A0 D1 78 F8",
            "3D 00 00 04 82 11 E9 2F EB 75 96 50 44 86 83 B8",
            "7D E5 22 AA 49 48 00")
        var dataStream = DataStream(bytes)
        let list = try PredecessorChangeList(dataStream: &dataStream)
        XCTAssertEqual(2, list.count)
        XCTAssertEqual(GUID(0x6FC8B003, 0x3DA6, 0x4A9E, 0xAC, 0x7E, 0x44, 0xA0, 0xD1, 0x78, 0xF8, 0x3D), list[0].namespaceGuid)
        XCTAssertEqual([0x00, 0x00, 0x04, 0x82], list[0].localId)
        XCTAssertEqual(GUID(0x75EB2FE9, 0x5096, 0x8644, 0x83, 0xB8, 0x7D, 0xE5, 0x22, 0xAA, 0x49, 0x48), list[1].namespaceGuid)
        XCTAssertEqual([0x00], list[1].localId)
        XCTAssertEqual(0, dataStream.remainingCount)

        var sized = DataStream(bytes)
        let sizedXid = try PredecessorChangeList.SizedXid(dataStream: &sized)
        XCTAssertEqual(20, sizedXid.size)
        XCTAssertEqual(list[0].localId, sizedXid.xid.localId)
        XCTAssertEqual(21, sized.position)
    }

    /// LocalId is 1 to 8 bytes, so an XID is 17 to 24 bytes.
    func testXIDSizes() throws {
        let guid = hexBytes("E0 B0 DC 75 B1 ED 1E 48 B5 CE EC 34 00 89 63 53")
        for size in 17...24 {
            let localId = (0..<(size - 16)).map { UInt8($0 + 1) }
            var dataStream = DataStream(guid + localId)
            let xid = try XID(dataStream: &dataStream, size: size)
            XCTAssertEqual(GUID(0x75DCB0E0, 0xEDB1, 0x481E, 0xB5, 0xCE, 0xEC, 0x34, 0x00, 0x89, 0x63, 0x53), xid.namespaceGuid)
            XCTAssertEqual(localId, xid.localId)
            XCTAssertEqual(0, dataStream.remainingCount)
        }
        for size in [0, 15, 16, 25, 32] {
            var dataStream = DataStream(guid + [UInt8](repeating: 0, count: 16))
            XCTAssertThrowsError(try XID(dataStream: &dataStream, size: size), "\(size)")
        }

        var badSizedXid = DataStream([16] + guid)
        XCTAssertThrowsError(try PredecessorChangeList(dataStream: &badSizedXid))
        var truncated = DataStream([22] + guid + [0, 0])
        XCTAssertThrowsError(try PredecessorChangeList(dataStream: &truncated))
    }

    // MARK: - [MS-OXOCFG] 2.2.7 Folder Flags

    func testExtendedFolderFlags() throws {
        let searchFolderId = hexBytes("00 11 22 33 44 55 66 77 88 99 AA BB CC DD EE FF")
        let bytes: [UInt8] = [0x01, 0x04, 0x00, 0x00, 0x00, 0x00]
            + [0x02, 0x10] + searchFolderId
            + [0x05, 0x04, 0x00, 0x00, 0x0C, 0x00]
            + [0x07, 0x00]
        var dataStream = DataStream(bytes)
        let flags = try ExtendedFolderFlags(dataStream: &dataStream)
        XCTAssertEqual(4, flags.subProperties.count)
        XCTAssertEqual(0x01, flags.subProperties[0].id)
        XCTAssertEqual(4, flags.subProperties[0].cb)
        XCTAssertEqual([0x00, 0x00, 0x00, 0x00], flags.subProperties[0].data)
        XCTAssertEqual(0x02, flags.subProperties[1].id)
        XCTAssertEqual(16, flags.subProperties[1].cb)
        XCTAssertEqual(searchFolderId, flags.subProperties[1].data)
        XCTAssertEqual(0x05, flags.subProperties[2].id)
        XCTAssertEqual(4, flags.subProperties[2].cb)
        // [MS-OXOCFG] 2.2.7.1.4: the little-endian integer value 0x000C0000.
        XCTAssertEqual([0x00, 0x00, 0x0C, 0x00], flags.subProperties[2].data)
        XCTAssertEqual(0x07, flags.subProperties[3].id)
        XCTAssertEqual(0, flags.subProperties[3].cb)
        XCTAssertEqual([], flags.subProperties[3].data)
        XCTAssertEqual(0, dataStream.remainingCount)

        var empty = DataStream([UInt8]())
        XCTAssertEqual(0, try ExtendedFolderFlags(dataStream: &empty).subProperties.count)
        var truncated = DataStream([0x01, 0x04, 0x00, 0x00])
        XCTAssertThrowsError(try ExtendedFolderFlags(dataStream: &truncated))
        var missingCb = DataStream([0x01])
        XCTAssertThrowsError(try ExtendedFolderFlags(dataStream: &missingCb))
    }

    // MARK: - [MS-OXCSTOR] 2.2.2.1.1.13 PidTagSerializedReplidGuidMap

    func testSerializedReplidGuidMap() throws {
        let guid1 = hexBytes("E0 B0 DC 75 B1 ED 1E 48 B5 CE EC 34 00 89 63 53")
        let guid2 = hexBytes("03 B0 C8 6F A6 3D 9E 4A AC 7E 44 A0 D1 78 F8 3D")
        // Residual data under 18 bytes can be ignored.
        let bytes = [0x01, 0x00] + guid1 + [0x05, 0x80] + guid2 + [0xAA, 0xBB, 0xCC]
        var dataStream = DataStream(bytes)
        let map = try SerializedReplidGuidMap(dataStream: &dataStream)
        XCTAssertEqual(2, map.values.count)
        XCTAssertEqual(0x0001, map.values[0].id)
        XCTAssertEqual(GUID(0x75DCB0E0, 0xEDB1, 0x481E, 0xB5, 0xCE, 0xEC, 0x34, 0x00, 0x89, 0x63, 0x53), map.values[0].guid)
        XCTAssertEqual(0x8005, map.values[1].id)
        XCTAssertEqual(GUID(0x6FC8B003, 0x3DA6, 0x4A9E, 0xAC, 0x7E, 0x44, 0xA0, 0xD1, 0x78, 0xF8, 0x3D), map.values[1].guid)
        XCTAssertEqual(3, dataStream.remainingCount)

        var empty = DataStream([UInt8]())
        XCTAssertEqual(0, try SerializedReplidGuidMap(dataStream: &empty).values.count)
    }

    static var allTests = [
        ("testConversationIndexSpecExample", testConversationIndexSpecExample),
        ("testConversationIndexFromOutlook", testConversationIndexFromOutlook),
        ("testConversationIndexWithTopBitsLayout", testConversationIndexWithTopBitsLayout),
        ("testConversationIndexLayoutsAgreeOnTheSameTime", testConversationIndexLayoutsAgreeOnTheSameTime),
        ("testConversationIndexResponseLevels", testConversationIndexResponseLevels),
        ("testConversationIndexRejectsBadSizes", testConversationIndexRejectsBadSizes),
        ("testReportTagSpecExample", testReportTagSpecExample),
        ("testReportTagRejectsBadCookie", testReportTagRejectsBadCookie),
        ("testReportTagCookieHasNoTerminator", testReportTagCookieHasNoTerminator),
        ("testReportTagRejectsUnterminatedCookie", testReportTagRejectsUnterminatedCookie),
        ("testReportTagEmptyANSIText", testReportTagEmptyANSIText),
        ("testReportTagANSIText", testReportTagANSIText),
        ("testVerbStreamSpecExample", testVerbStreamSpecExample),
        ("testVerbStreamHandBuilt", testVerbStreamHandBuilt),
        ("testVerbStreamRejectsBadVersions", testVerbStreamRejectsBadVersions),
        ("testBusinessCardDisplayDefinitionFromOutlook", testBusinessCardDisplayDefinitionFromOutlook),
        ("testFieldInfoBits", testFieldInfoBits),
        ("testFieldInfoFontSize", testFieldInfoFontSize),
        ("testBusinessCardDisplayDefinitionHandBuilt", testBusinessCardDisplayDefinitionHandBuilt),
        ("testBusinessCardDisplayDefinitionExtraInfoStaysInsideItsSize", testBusinessCardDisplayDefinitionExtraInfoStaysInsideItsSize),
        ("testBusinessCardDisplayDefinitionRejectsBadHeader", testBusinessCardDisplayDefinitionRejectsBadHeader),
        ("testDistributionListStream", testDistributionListStream),
        ("testDistributionListStreamFlags", testDistributionListStreamFlags),
        ("testDistributionListStreamRejectsBadFields", testDistributionListStreamRejectsBadFields),
        ("testTRowSetSpecExample", testTRowSetSpecExample),
        ("testTRowSetOffsetsAreRelativeToTheRowSet", testTRowSetOffsetsAreRelativeToTheRowSet),
        ("testTRowSetRejectsBadInput", testTRowSetRejectsBadInput),
        ("testContactLinkEntryFromOutlook", testContactLinkEntryFromOutlook),
        ("testContactLinkEntryHandBuilt", testContactLinkEntryHandBuilt),
        ("testContactLinkEntryRejectsWrongFieldSize", testContactLinkEntryRejectsWrongFieldSize),
        ("testPredecessorChangeListSpecExample", testPredecessorChangeListSpecExample),
        ("testPredecessorChangeListFromOutlook", testPredecessorChangeListFromOutlook),
        ("testXIDSizes", testXIDSizes),
        ("testExtendedFolderFlags", testExtendedFolderFlags),
        ("testSerializedReplidGuidMap", testSerializedReplidGuidMap),
    ]
}
