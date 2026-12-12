//
//  EntryIDSpecTests.swift
//
//
//  Created by Hugh Bellamy on 12/12/2026.
//

import DataStream
import Foundation
import WindowsDataTypes
import XCTest
@testable import MAPI

/// Checks the EntryID and identifier parsers field by field against [MS-OXCDATA], [MS-PST], [MS-OXOCNTC] and [MS-OXOSFLD],
/// using the specs' example bytes where they have them and vectors built from the field tables otherwise.
final class EntryIDSpecTests: XCTestCase {
    // MARK: - Helpers

    /// Parses space-separated hex bytes, as printed in the specs.
    private func hex(_ string: String) -> [UInt8] {
        return string.split(whereSeparator: { $0 == " " || $0 == "\n" }).map { UInt8($0, radix: 16)! }
    }

    private func guid(_ bytes: [UInt8]) -> GUID {
        var dataStream = DataStream(Data(bytes))
        return try! GUID(dataStream: &dataStream)
    }

    private func le16(_ value: UInt16) -> [UInt8] {
        return [UInt8(value & 0xFF), UInt8(value >> 8)]
    }

    private let le32 = EntryIDFixtures.le32
    private let zero = EntryIDFixtures.zeroFlags
    private let ascii = EntryIDFixtures.ascii
    private let unicode = EntryIDFixtures.unicode

    /// Reads `bytes` with `getEntryID` and checks that exactly `bytes.count` bytes were consumed.
    private func parse(_ bytes: [UInt8], file: StaticString = #filePath, line: UInt = #line) throws -> EntryID {
        var dataStream = DataStream(Data(bytes))
        let entryID = try getEntryID(dataStream: &dataStream, size: bytes.count)
        XCTAssertEqual(bytes.count, dataStream.position, "stream not fully consumed", file: file, line: line)
        return entryID
    }

    /// Checks that `entryID` writes back exactly `bytes`.
    private func assertWrites(_ entryID: EntryID, _ bytes: [UInt8], file: StaticString = #filePath, line: UInt = #line) {
        var output = OutputDataStream()
        entryID.write(to: &output)
        XCTAssertEqual(bytes, [UInt8](output.data), file: file, line: line)
        XCTAssertEqual(bytes.count, entryID.dataSize, file: file, line: line)
    }

    private func assertThrows(_ bytes: [UInt8], size: Int? = nil, file: StaticString = #filePath, line: UInt = #line) {
        var dataStream = DataStream(Data(bytes))
        XCTAssertThrowsError(try getEntryID(dataStream: &dataStream, size: size ?? bytes.count), file: file, line: line)
    }

    // Provider UIDs, as wire bytes.
    private let publicStoreUid = EntryIDFixtures.messageProviderUid
    private let storeUid = EntryIDFixtures.storeProviderUid
    private let publicFolderStoreObject = [UInt8]([
        0x1C, 0x83, 0x02, 0x10, 0xAA, 0x66, 0x11, 0xCD, 0x9B, 0xC8, 0x00, 0xAA, 0x00, 0x2F, 0xC4, 0x5A
    ])
    /// A mailbox GUID: the ProviderUID of objects in a private mailbox ([MS-OXCDATA] 2.2.4.1).
    private let mailboxGuid = [UInt8]([
        0xC2, 0x42, 0x42, 0x82, 0x60, 0x00, 0x16, 0x47, 0xAD, 0xA9, 0x5C, 0x07, 0x77, 0xB7, 0x4B, 0xE2
    ])
    private let databaseGuid = [UInt8]([
        0x61, 0x2A, 0x7B, 0xAB, 0x49, 0xF6, 0x4E, 0x4B, 0x9C, 0x52, 0xDB, 0xFB, 0x5A, 0x53, 0xAA, 0x1C
    ])

    // MARK: - [MS-OXOCNTC] 4.2 Creating a Personal Distribution List

    /// PidLidDistributionListMembers BLOB1 (100 bytes): a Unicode One-Off EntryID.
    private lazy var specOneOff = hex("""
        00 00 00 00 81 2B 1F A4 BE A3 10 19 9D 6E 00 DD 01 0F 54 02 00 00 01 80
        54 00 68 00 6F 00 6D 00 61 00 73 00 20 00 48 00 61 00 6D 00 62 00 6F 00 72 00 67 00 00 00
        53 00 4D 00 54 00 50 00 00 00
        75 00 73 00 65 00 72 00 31 00 40 00 65 00 78 00 61 00 6D 00 70 00 6C 00 65 00 2E 00 63 00 6F 00 6D 00 00 00
        """)

    /// PidLidDistributionListMembers BLOB2 (91 bytes): a WrappedEntryId around a contact's Message EntryID.
    private lazy var specWrapped = hex("""
        00 00 00 00 C0 91 AD D3 51 9D CF 11 A4 A9 00 AA 00 47 FA A4 C3
        00 00 00 00 C2 42 42 82 60 00 16 47 AD A9 5C 07 77 B7 4B E2 07 00
        61 2A 7B AB 49 F6 4E 4B 9C 52 DB FB 5A 53 AA 1C 00 00 00 F0 4E A6 00 00
        61 2A 7B AB 49 F6 4E 4B 9C 52 DB FB 5A 53 AA 1C 00 00 00 F0 D5 B0 00 00
        """)

    /// The 70-byte Message EntryID inside `specWrapped`.
    private var specMessage: [UInt8] {
        return Array(specWrapped[21...])
    }

    /// PidLidDistributionListOneOffMembers BLOB2 (172 bytes).
    private lazy var specOneOff2 = hex("""
        00 00 00 00 81 2B 1F A4 BE A3 10 19 9D 6E 00 DD 01 0F 54 02 00 00 01 80
        75 00 73 00 65 00 72 00 31 00 30 00 20 00 28 00 75 00 73 00 65 00 72 00 31 00 30 00 40 00 73 00
        7A 00 66 00 6B 00 75 00 6B 00 2D 00 64 00 6F 00 6D 00 2E 00 65 00 78 00 6A 00 6D 00 70 00 6C 00
        65 00 2E 00 63 00 6F 00 6D 00 29 00 00 00 53 00 4D 00 54 00 50 00 00 00
        75 00 73 00 65 00 72 00 31 00 30 00 40 00 73 00 7A 00 66 00 6B 00 75 00 6B 00 2D 00 64 00 6F 00
        6D 00 2E 00 65 00 78 00 6A 00 6D 00 70 00 6C 00 65 00 2E 00 63 00 6F 00 6D 00 00 00
        """)

    func testSpecExampleOneOffEntryIDs() throws {
        XCTAssertEqual(100, specOneOff.count)
        let oneOff = try XCTUnwrap(try parse(specOneOff) as? OneOffEntryID)
        XCTAssertEqual(0x00000000, oneOff.flags)
        XCTAssertEqual(OneOffEntryID.providerUid, oneOff.providerUid)
        XCTAssertEqual(0x0000, oneOff.version)
        XCTAssertEqual(0x8001, oneOff.entryFlags.rawValue)
        XCTAssertTrue(oneOff.entryFlags.contains(.unicode))
        XCTAssertTrue(oneOff.entryFlags.contains(.noRichInfo))
        XCTAssertFalse(oneOff.entryFlags.contains(.noLookup))
        XCTAssertEqual(0, oneOff.entryFlags.format)
        XCTAssertEqual(0, oneOff.entryFlags.macAttachmentEncoding)
        XCTAssertEqual("Thomas Hamborg", oneOff.displayName)
        XCTAssertEqual("SMTP", oneOff.addressType)
        XCTAssertEqual("user1@example.com", oneOff.emailAddress)
        assertWrites(oneOff, specOneOff)

        XCTAssertEqual(172, specOneOff2.count)
        let oneOff2 = try XCTUnwrap(try parse(specOneOff2) as? OneOffEntryID)
        XCTAssertEqual("user10 (user10@szfkuk-dom.exjmple.com)", oneOff2.displayName)
        XCTAssertEqual("SMTP", oneOff2.addressType)
        XCTAssertEqual("user10@szfkuk-dom.exjmple.com", oneOff2.emailAddress)
        assertWrites(oneOff2, specOneOff2)
    }

    func testSpecExampleWrappedEntryId() throws {
        XCTAssertEqual(91, specWrapped.count)
        let wrapped = try XCTUnwrap(try parse(specWrapped) as? WrappedEntryId)
        XCTAssertEqual(0x00000000, wrapped.flags)
        XCTAssertEqual(WrappedEntryId.providerUid, wrapped.providerUid)
        XCTAssertEqual(guid(EntryIDFixtures.wrappedProviderUid), wrapped.providerUid)
        // 0xC3: Contact object (3), Email1 (4), not a one-off (0x80).
        XCTAssertEqual(0xC3, wrapped.type)
        XCTAssertEqual(0x03, wrapped.type & 0x0F)
        XCTAssertEqual(0x04, (wrapped.type & 0x70) >> 4)
        XCTAssertEqual(0x80, wrapped.type & 0x80)

        let message = try XCTUnwrap(wrapped.embeddedEntryID as? MessageEntryID)
        assertSpecMessage(message)
        assertWrites(wrapped, specWrapped)
    }

    private func assertSpecMessage(_ message: MessageEntryID, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(0x00000000, message.flags, file: file, line: line)
        XCTAssertEqual(guid(mailboxGuid), message.providerUid, file: file, line: line)
        XCTAssertEqual(.privateMessage, message.messageType, file: file, line: line)
        XCTAssertEqual(guid(databaseGuid), message.folderDatabaseGuid, file: file, line: line)
        // GlobalCounter is read least significant byte first (see the report: Exchange writes it most significant first).
        XCTAssertEqual(0xA6_4E_F0_00_00_00, message.folderGlobalCounter, file: file, line: line)
        XCTAssertEqual(0x0000, message.pad1, file: file, line: line)
        XCTAssertEqual(guid(databaseGuid), message.messageDatabaseGuid, file: file, line: line)
        XCTAssertEqual(0xB0_D5_F0_00_00_00, message.messageGlobalCounter, file: file, line: line)
        XCTAssertEqual(0x0000, message.pad2, file: file, line: line)
    }

    // MARK: - [MS-OXCDATA] 2.2.3 General EntryID

    func testGeneralEntryID() throws {
        let bytes = zero + mailboxGuid + [0xDE, 0xAD, 0xBE, 0xEF, 0x01]
        let general = try XCTUnwrap(try parse(bytes) as? GeneralEntryID)
        XCTAssertEqual(0x00000000, general.flags)
        XCTAssertEqual(guid(mailboxGuid), general.providerUid)
        XCTAssertEqual([0xDE, 0xAD, 0xBE, 0xEF, 0x01], general.providerData)
        assertWrites(general, bytes)

        // Non-zero flags (a short-term EntryID) is still a General EntryID.
        let shortTerm = le32(0x12345678) + mailboxGuid
        let shortTermID = try XCTUnwrap(try parse(shortTerm) as? GeneralEntryID)
        XCTAssertEqual(0x12345678, shortTermID.flags)
        XCTAssertEqual([], shortTermID.providerData)
    }

    func testGetEntryIDRejectsBadSizes() {
        let bytes = zero + mailboxGuid + [0x00]
        assertThrows(bytes, size: 19)
        assertThrows(bytes, size: bytes.count + 1)
        assertThrows(bytes, size: -1)
    }

    // MARK: - [MS-OXCDATA] 2.2.4.1 Folder EntryID

    func testPublicFolderEntryID() throws {
        let bytes = zero + publicStoreUid + [0x03, 0x00] + databaseGuid + [0x01, 0x02, 0x03, 0x04, 0x05, 0x06] + [0x00, 0x00]
        XCTAssertEqual(46, bytes.count)
        let folder = try XCTUnwrap(try parse(bytes) as? FolderEntryID)
        XCTAssertEqual(0x00000000, folder.flags)
        XCTAssertEqual(FolderEntryID.providerUid, folder.providerUid)
        XCTAssertEqual(guid(publicStoreUid), folder.providerUid)
        XCTAssertEqual(.publicFolder, folder.folderType)
        XCTAssertEqual(guid(databaseGuid), folder.databaseGuid)
        XCTAssertEqual(0x06_05_04_03_02_01, folder.globalCounter)
        XCTAssertEqual(0x0000, folder.pad)
        assertWrites(folder, bytes)

        // Pad MUST be zero.
        var badPad = bytes
        badPad[45] = 0x01
        assertThrows(badPad)
        // Flags MUST be zero.
        var badFlags = bytes
        badFlags[0] = 0x01
        assertThrows(badFlags)
        // FolderType must be one of the Store object types.
        var badType = bytes
        badType[20] = 0x02
        assertThrows(badType)
    }

    func testPrivateFolderEntryID() throws {
        let bytes = zero + mailboxGuid + [0x01, 0x00] + databaseGuid + [0x00, 0x00, 0x00, 0xF0, 0x4E, 0xA6] + [0x00, 0x00]
        let folder = try XCTUnwrap(try parse(bytes) as? FolderEntryID)
        XCTAssertEqual(0x00000000, folder.flags)
        XCTAssertEqual(guid(mailboxGuid), folder.providerUid)
        XCTAssertEqual(.privateFolder, folder.folderType)
        XCTAssertEqual(guid(databaseGuid), folder.databaseGuid)
        XCTAssertEqual(0xA6_4E_F0_00_00_00, folder.globalCounter)
        XCTAssertEqual(0x0000, folder.pad)
        assertWrites(folder, bytes)
    }

    /// An unknown provider's 46- or 70-byte EntryID that isn't a Folder or Message EntryID is still a General EntryID.
    func testUnknownProviderEntryIDsOfFolderAndMessageLengthAreGeneral() throws {
        for count in [46, 70] {
            let providerData = [UInt8](repeating: 0xFF, count: count - 20)
            let bytes = zero + mailboxGuid + providerData
            let general = try XCTUnwrap(try parse(bytes) as? GeneralEntryID, "\(count)")
            XCTAssertEqual(guid(mailboxGuid), general.providerUid)
            XCTAssertEqual(providerData, general.providerData)
            assertWrites(general, bytes)
        }
    }

    // MARK: - [MS-OXCDATA] 2.2.4.2 Message EntryID

    func testMessageEntryID() throws {
        let message = try XCTUnwrap(try parse(specMessage) as? MessageEntryID)
        assertSpecMessage(message)
        assertWrites(message, specMessage)

        var direct = DataStream(Data(specMessage))
        assertSpecMessage(try MessageEntryID(dataStream: &direct, size: specMessage.count))
        XCTAssertEqual(70, direct.position)

        let publicMessage = zero + publicStoreUid + [0x09, 0x00] + Array(specMessage[22...])
        let parsed = try XCTUnwrap(try parse(publicMessage) as? MessageEntryID)
        XCTAssertEqual(MessageEntryID.providerUid, parsed.providerUid)
        XCTAssertEqual(.publicMessage, parsed.messageType)

        var badPad1 = specMessage
        badPad1[45] = 0x01
        var direct2 = DataStream(Data(badPad1))
        XCTAssertThrowsError(try MessageEntryID(dataStream: &direct2, size: badPad1.count))
        var badPad2 = specMessage
        badPad2[69] = 0x01
        var direct3 = DataStream(Data(badPad2))
        XCTAssertThrowsError(try MessageEntryID(dataStream: &direct3, size: badPad2.count))
    }

    func testStoreObjectTypeValues() {
        XCTAssertEqual(0x0001, StoreObjectType.privateFolder.rawValue)
        XCTAssertEqual(0x0003, StoreObjectType.publicFolder.rawValue)
        XCTAssertEqual(0x0005, StoreObjectType.mappedPublicFolder.rawValue)
        XCTAssertEqual(0x0007, StoreObjectType.privateMessage.rawValue)
        XCTAssertEqual(0x0009, StoreObjectType.publicMessage.rawValue)
        XCTAssertEqual(0x000B, StoreObjectType.mappedPublicMessage.rawValue)
        XCTAssertEqual(0x000C, StoreObjectType.publicNewsgroupFolder.rawValue)
    }

    // MARK: - [MS-OXCDATA] 2.2.4.3 Store Object EntryID

    func testMailboxStoreEntryID() throws {
        let bytes = EntryIDFixtures.emsmdb
        let store = try XCTUnwrap(try parse(bytes) as? StoreEntryID)
        XCTAssertEqual(0x00000000, store.flags)
        XCTAssertEqual(StoreEntryID.providerUid, store.providerUid)
        XCTAssertEqual(guid(storeUid), store.providerUid)
        XCTAssertEqual(0x00, store.version)
        XCTAssertEqual(0x00, store.flag)
        XCTAssertEqual("emsmdb.dll", store.dllFileName)
        let data = try XCTUnwrap(store.wrappedProviderData as? EMSMDBEntryIdData)
        XCTAssertEqual(0x00000000, data.flags)
        XCTAssertEqual(StoreEntryID.mailboxStoreObject, data.providerUid)
        XCTAssertEqual(guid(EntryIDFixtures.mailboxStoreObject), data.providerUid)
        XCTAssertEqual(0x0000000C, data.wrappedType.rawValue)
        XCTAssertEqual("SERVER", data.serverShortName)
        XCTAssertEqual("/o=Org/ou=Site/cn=Recipients/cn=user", data.mailboxDN)
        XCTAssertNil(data.entryIdV2)
        XCTAssertNil(data.entryIdV3)
        assertWrites(store, bytes)
    }

    func testPublicStoreEntryID() throws {
        let bytes = zero + storeUid + [0x00, 0x00] + EntryIDFixtures.padded("emsmdb.dll")
            + zero + publicFolderStoreObject + le32(0x06) + ascii("PFSERVER")
        let store = try XCTUnwrap(try parse(bytes) as? StoreEntryID)
        let data = try XCTUnwrap(store.wrappedProviderData as? EMSMDBEntryIdData)
        XCTAssertEqual(StoreEntryID.publicFolderStoreObject, data.providerUid)
        XCTAssertEqual(0x00000006, data.wrappedType.rawValue)
        XCTAssertEqual("PFSERVER", data.serverShortName)
        // MailboxDN is present only for mailbox databases.
        XCTAssertNil(data.mailboxDN)
        assertWrites(store, bytes)
    }

    /// WrappedType MUST be %x0C.00.00.00 for a mailbox and %x06.00.00.00 for a public message store.
    func testStoreEntryIDWrappedTypeMustMatchStore() {
        let mailboxAsPublic = zero + storeUid + [0x00, 0x00] + EntryIDFixtures.padded("emsmdb.dll")
            + zero + EntryIDFixtures.mailboxStoreObject + le32(0x06) + ascii("SERVER") + ascii("/o=Org")
        assertThrows(mailboxAsPublic)

        let publicAsMailbox = zero + storeUid + [0x00, 0x00] + EntryIDFixtures.padded("emsmdb.dll")
            + zero + publicFolderStoreObject + le32(0x0C) + ascii("PFSERVER") + ascii("/o=Org")
        assertThrows(publicAsMailbox)

        // The old check compared against 0x0C0000, which no valid entry contains.
        let shifted = zero + storeUid + [0x00, 0x00] + EntryIDFixtures.padded("emsmdb.dll")
            + zero + EntryIDFixtures.mailboxStoreObject + le32(0x0C0000) + ascii("SERVER") + ascii("/o=Org")
        assertThrows(shifted)
    }

    func testStoreEntryIDVersionAndFlagMustBeZero() {
        var badVersion = EntryIDFixtures.emsmdb
        badVersion[20] = 0x01
        assertThrows(badVersion)
        var badFlag = EntryIDFixtures.emsmdb
        badFlag[21] = 0x01
        assertThrows(badFlag)
    }

    func testStoreEntryIDV2AndV3() throws {
        let v3Store = try XCTUnwrap(try parse(EntryIDFixtures.emsmdbV3) as? StoreEntryID)
        let v3 = try XCTUnwrap((v3Store.wrappedProviderData as? EMSMDBEntryIdData)?.entryIdV3)
        XCTAssertEqual(EMSMDBEntryIdData.EntryIDV3.magic, v3.magic)
        XCTAssertEqual(0x00000002, v3.version)
        XCTAssertEqual(16, v3.offsetSmtpAddress)
        XCTAssertEqual("user@example.com", v3.smtpAddress)
        XCTAssertEqual(0x0000, v3.reserved)
        XCTAssertEqual(UInt32(16 + 34 + 2), v3.size)

        let v2Store = try XCTUnwrap(try parse(EntryIDFixtures.emsmdbV2) as? StoreEntryID)
        let v2 = try XCTUnwrap((v2Store.wrappedProviderData as? EMSMDBEntryIdData)?.entryIdV2)
        XCTAssertEqual(EMSMDBEntryIdData.EntryIDV2.magic, v2.magic)
        XCTAssertEqual(0x00000001, v2.version)
        XCTAssertEqual(20, v2.offsetDN)
        XCTAssertEqual("/o=Org/cn=Servers/cn=SERVER", v2.serverDN)
        XCTAssertEqual("server.example.com", v2.serverFQDN)
        XCTAssertEqual(0x0000, v2.reserved)
    }

    func testPSTStoreEntryIDs() throws {
        let unicodeStore = try XCTUnwrap(try parse(EntryIDFixtures.mspstUnicode) as? StoreEntryID)
        XCTAssertEqual("mspst.dll", unicodeStore.dllFileName)
        let unicodeData = try XCTUnwrap(unicodeStore.wrappedProviderData as? MSPSTEntryIdData)
        XCTAssertEqual(guid(EntryIDFixtures.pstProviderUid), unicodeData.providerUid)
        XCTAssertEqual(0x00, unicodeData.bReserved)
        XCTAssertEqual("", unicodeData.pathAscii)
        XCTAssertEqual("C:\\Outlook.pst", unicodeData.pathUnicode)

        let asciiStore = try XCTUnwrap(try parse(EntryIDFixtures.mspstAscii) as? StoreEntryID)
        let asciiData = try XCTUnwrap(asciiStore.wrappedProviderData as? MSPSTEntryIdData)
        XCTAssertEqual("C:\\WINDOWS\\outlook.pst", asciiData.pathAscii)
        XCTAssertNil(asciiData.pathUnicode)

        let pstprx = try XCTUnwrap(try parse(EntryIDFixtures.pstprx) as? StoreEntryID)
        XCTAssertEqual("PSTPRX.DLL", pstprx.dllFileName)
        let pstprxData = try XCTUnwrap(pstprx.wrappedProviderData as? PSTPRXEntryIdData)
        XCTAssertEqual(0x00000000, pstprxData.flags)
        XCTAssertEqual(guid(EntryIDFixtures.pstProviderUid), pstprxData.providerUid)
        XCTAssertEqual(0x00, pstprxData.bReserved)
        XCTAssertNil(pstprxData.pathUnicode)
    }

    // MARK: - [MS-OXCDATA] 2.2.2 NNTP Newsgroup Folder EntryID

    func testNNTPNewsgroupFolderEntryID() throws {
        let bytes = zero + storeUid + [0x0C, 0x00] + ascii("comp.lang.swift")
        let newsgroup = try XCTUnwrap(try parse(bytes) as? NNTPNewsgroupFolderEntryID)
        XCTAssertEqual(0x00000000, newsgroup.flags)
        XCTAssertEqual(guid(storeUid), newsgroup.providerUid)
        XCTAssertEqual(0x000C, newsgroup.folderType)
        XCTAssertEqual("comp.lang.swift", newsgroup.newsgroupName)
        assertWrites(newsgroup, bytes)

        // Missing terminator within the EntryID.
        assertThrows(zero + storeUid + [0x0C, 0x00] + Array("abc".utf8))
        var badFlags = bytes
        badFlags[3] = 0x80
        assertThrows(badFlags)
    }

    // MARK: - [MS-OXCDATA] 2.2.5.1 One-Off EntryID

    func testOneOffEntryIDFlags() throws {
        // Flags word 0x1056: L set, Format b'1011' (TextAndHtml, word value 0x0016), MAE b'10' (AppleSingle, 0x0040), ANSI.
        let bytes = zero + EntryIDFixtures.oneOffProviderUid + [0x00, 0x00] + [0x56, 0x10]
            + ascii("Jo") + ascii("SMTP") + ascii("jo@example.com")
        let oneOff = try XCTUnwrap(try parse(bytes) as? OneOffEntryID)
        XCTAssertEqual(0x1056, oneOff.entryFlags.rawValue)
        XCTAssertTrue(oneOff.entryFlags.contains(.noLookup))
        XCTAssertFalse(oneOff.entryFlags.contains(.unicode))
        XCTAssertFalse(oneOff.entryFlags.contains(.noRichInfo))
        XCTAssertEqual(0b1011, oneOff.entryFlags.format)
        XCTAssertEqual(0b10, oneOff.entryFlags.macAttachmentEncoding)
        XCTAssertEqual("Jo", oneOff.displayName)
        XCTAssertEqual("SMTP", oneOff.addressType)
        XCTAssertEqual("jo@example.com", oneOff.emailAddress)
        assertWrites(oneOff, bytes)

        // Real-world MIME one-off: 01 90 = Unicode, no lookup, no rich info.
        var mime = specOneOff
        mime[23] = 0x90
        let mimeOneOff = try XCTUnwrap(try parse(mime) as? OneOffEntryID)
        XCTAssertEqual([.unicode, .noLookup, .noRichInfo], mimeOneOff.entryFlags)
    }

    func testOneOffEntryIDMustFillItsSize() {
        // A trailing byte beyond the three strings.
        assertThrows(specOneOff + [0x00])
        // The size ends inside the strings.
        var dataStream = DataStream(Data(specOneOff))
        XCTAssertThrowsError(try OneOffEntryID(dataStream: &dataStream, size: specOneOff.count - 2))
        // Version MUST be zero.
        var badVersion = specOneOff
        badVersion[20] = 0x01
        assertThrows(badVersion)
    }

    // MARK: - [MS-OXCDATA] 2.2.5.2 Address Book EntryID

    func testAddressBookEntryID() throws {
        let types: [(UInt32, AddressBookEntryType)] = [
            (0x00000000, .localMailUser),
            (0x00000001, .distributionList),
            (0x00000002, .bulletinBoardOrPublicFolder),
            (0x00000003, .automatedMailbox),
            (0x00000004, .organizationalMailbox),
            (0x00000005, .privateDistributionList),
            (0x00000006, .remoteMailUser),
            (0x00000100, .container),
            (0x00000101, .template),
            (0x00000102, .oneOffUser),
            (0x00000200, .search),
        ]
        for (raw, type) in types {
            let bytes = zero + EntryIDFixtures.addressBookProviderUid + le32(1) + le32(raw) + ascii("/o=Org/cn=user")
            let entry = try XCTUnwrap(try parse(bytes) as? AddressBookEntryID)
            XCTAssertEqual(0x00000000, entry.flags)
            XCTAssertEqual(AddressBookEntryID.providerUid, entry.providerUid)
            XCTAssertEqual(guid(EntryIDFixtures.addressBookProviderUid), entry.providerUid)
            XCTAssertEqual(0x00000001, entry.version)
            XCTAssertEqual(type, entry.type)
            XCTAssertEqual("/o=Org/cn=user", entry.x500DN)
            assertWrites(entry, bytes)
        }

        assertThrows(zero + EntryIDFixtures.addressBookProviderUid + le32(2) + le32(0) + ascii("/o=Org"))
        assertThrows(zero + EntryIDFixtures.addressBookProviderUid + le32(1) + le32(7) + ascii("/o=Org"))
        assertThrows(zero + EntryIDFixtures.addressBookProviderUid + le32(1) + le32(0) + ascii("/o=Org") + [0x00])
    }

    // MARK: - [MS-OXCDATA] 2.2.5.3 Contact Address EntryID and 2.2.5.4 Personal Distribution List EntryID

    private func contactAddress(type: UInt32, index: UInt32, extra: [UInt8] = []) -> [UInt8] {
        return zero + EntryIDFixtures.contactAddressProviderUid + le32(3) + le32(type) + le32(index)
            + le32(UInt32(specMessage.count)) + specMessage + extra
    }

    func testContactAddressEntryID() throws {
        for index in UInt32(0)...5 {
            let bytes = contactAddress(type: 4, index: index)
            let entry = try XCTUnwrap(try parse(bytes) as? ContactAddressEntryID)
            XCTAssertEqual(0x00000000, entry.flags)
            XCTAssertEqual(ContactAddressEntryID.providerUid, entry.providerUid)
            XCTAssertEqual(guid(EntryIDFixtures.contactAddressProviderUid), entry.providerUid)
            XCTAssertEqual(0x00000003, entry.version)
            XCTAssertEqual(.user, entry.type)
            guard case let .distributionListOrUser(data) = entry.data else {
                XCTFail("wrong data")
                continue
            }
            XCTAssertEqual(index, data.index)
            XCTAssertEqual(70, data.entryIdCount)
            assertSpecMessage(try XCTUnwrap(data.entryIdBytes as? MessageEntryID))
            assertWrites(entry, bytes)
        }

        // Index MUST be 0 through 5.
        assertThrows(contactAddress(type: 4, index: 6))
        assertThrows(contactAddress(type: 4, index: 0xFF))
        // Version MUST be 3.
        var badVersion = contactAddress(type: 4, index: 0)
        badVersion[20] = 0x02
        assertThrows(badVersion)
    }

    func testPersonalDistributionListEntryID() throws {
        let bytes = contactAddress(type: 5, index: 0xFF)
        let entry = try XCTUnwrap(try parse(bytes) as? ContactAddressEntryID)
        XCTAssertEqual(0x00000003, entry.version)
        XCTAssertEqual(.distributionList, entry.type)
        guard case let .distributionListOrUser(data) = entry.data else {
            return XCTFail("wrong data")
        }
        XCTAssertEqual(0x000000FF, data.index)
        XCTAssertEqual(70, data.entryIdCount)
        assertSpecMessage(try XCTUnwrap(data.entryIdBytes as? MessageEntryID))
        assertWrites(entry, bytes)

        // Index MUST be %xFF.00.00.00.
        assertThrows(contactAddress(type: 5, index: 0))
    }

    /// <4>/<5>: Outlook 2003 and 2007 can leave 3 extra bytes at the end.
    func testContactAddressEntryIDTrailingBytes() throws {
        let three = contactAddress(type: 4, index: 1, extra: [0xAA, 0xBB, 0xCC])
        let entry = try XCTUnwrap(try parse(three) as? ContactAddressEntryID)
        XCTAssertEqual(.user, entry.type)
        let dl = contactAddress(type: 5, index: 0xFF, extra: [0x00, 0x00, 0x00])
        XCTAssertNoThrow(try parse(dl))

        assertThrows(contactAddress(type: 4, index: 1, extra: [0xAA, 0xBB]))
        assertThrows(contactAddress(type: 4, index: 1, extra: [0xAA, 0xBB, 0xCC, 0xDD]))
    }

    // MARK: - [MS-OXOCNTC] 2.2.2.2.4.1.1 WrappedEntryId

    func testWrappedEntryIdTypes() throws {
        let wrappedUid = EntryIDFixtures.wrappedProviderUid

        // 0: One-Off EntryID.
        let oneOffBytes = zero + wrappedUid + [0x00] + specOneOff
        let oneOff = try XCTUnwrap(try parse(oneOffBytes) as? WrappedEntryId)
        XCTAssertEqual(0x00, oneOff.type)
        XCTAssertEqual("Thomas Hamborg", (oneOff.embeddedEntryID as? OneOffEntryID)?.displayName)
        assertWrites(oneOff, oneOffBytes)

        // 4: Personal Distribution List object, as a Message EntryID.
        let dlBytes = zero + wrappedUid + [0xB4] + specMessage
        let dl = try XCTUnwrap(try parse(dlBytes) as? WrappedEntryId)
        XCTAssertEqual(0xB4, dl.type)
        assertSpecMessage(try XCTUnwrap(dl.embeddedEntryID as? MessageEntryID))
        assertWrites(dl, dlBytes)

        // 3 and 4 in a PST: the embedded EntryID is the PST's 24-byte ENTRYID.
        for type: UInt8 in [0xC3, 0xB4] {
            let pstEntry = zero + EntryIDFixtures.pstProviderUid + le32(0x00200024)
            let pstBytes = zero + wrappedUid + [type] + pstEntry
            let pst = try XCTUnwrap(try parse(pstBytes) as? WrappedEntryId)
            let general = try XCTUnwrap(pst.embeddedEntryID as? GeneralEntryID)
            XCTAssertEqual(guid(EntryIDFixtures.pstProviderUid), general.providerUid)
            XCTAssertEqual(le32(0x00200024), general.providerData)
            assertWrites(pst, pstBytes)
        }

        // 5 and 6: Address Book EntryIDs.
        for (type, abType) in [(UInt8(0xB5), UInt32(0)), (UInt8(0xB6), UInt32(1))] {
            let ab = zero + EntryIDFixtures.addressBookProviderUid + le32(1) + le32(abType) + ascii("/o=Org/cn=x")
            let bytes = zero + wrappedUid + [type] + ab
            let wrapped = try XCTUnwrap(try parse(bytes) as? WrappedEntryId)
            XCTAssertEqual(type, wrapped.type)
            XCTAssertEqual(abType, (wrapped.embeddedEntryID as? AddressBookEntryID)?.type.rawValue)
            assertWrites(wrapped, bytes)
        }

        // Unassigned type values.
        for type: UInt8 in [0x01, 0x02, 0x07, 0x0F] {
            assertThrows(zero + wrappedUid + [type] + specOneOff)
        }

        // Too short to hold the Type byte.
        var dataStream = DataStream(Data(zero + wrappedUid))
        XCTAssertThrowsError(try WrappedEntryId(dataStream: &dataStream, size: 20))
    }

    // MARK: - [MS-OXCDATA] 2.3.1 EntryList

    func testEntryList() throws {
        let ab = zero + EntryIDFixtures.addressBookProviderUid + le32(1) + le32(0) + ascii("/o=Org/cn=user")
        let general = zero + mailboxGuid + [0x01, 0x02, 0x03]
        let bytes = le32(2) + le32(0xDEADBEEF)
            + le32(UInt32(ab.count)) + le32(0x11111111)
            + le32(UInt32(general.count)) + le32(0x22222222)
            + ab + general
        var dataStream = DataStream(Data(bytes))
        let list = try EntryList(dataStream: &dataStream)
        XCTAssertEqual(bytes.count, dataStream.position)
        XCTAssertEqual(2, list.entryCount)
        XCTAssertEqual(0xDEADBEEF, list.pad)
        XCTAssertEqual(2, list.entryLengths.count)
        XCTAssertEqual(UInt32(ab.count), list.entryLengths[0].length)
        XCTAssertEqual(0x11111111, list.entryLengths[0].pad)
        XCTAssertEqual(UInt32(general.count), list.entryLengths[1].length)
        XCTAssertEqual(0x22222222, list.entryLengths[1].pad)
        XCTAssertEqual("/o=Org/cn=user", (list.entryIDs[0] as? AddressBookEntryID)?.x500DN)
        XCTAssertEqual([0x01, 0x02, 0x03], (list.entryIDs[1] as? GeneralEntryID)?.providerData)

        let empty = le32(0) + le32(0)
        var emptyStream = DataStream(Data(empty))
        XCTAssertEqual(0, try EntryList(dataStream: &emptyStream).entryIDs.count)
        XCTAssertEqual(8, emptyStream.position)
    }

    func testEntryListWithHugeCountThrows() {
        var dataStream = DataStream(Data(le32(0xFFFFFFFF) + le32(0) + le32(20) + le32(0)))
        XCTAssertThrowsError(try EntryList(dataStream: &dataStream))
    }

    // MARK: - [MS-OXCDATA] 2.3.2 FlatEntry and 2.3.3 FlatEntryList

    private func general(_ dataCount: Int) -> [UInt8] {
        return zero + mailboxGuid + [UInt8](repeating: UInt8(dataCount), count: dataCount)
    }

    func testFlatEntry() throws {
        let entry = general(3)
        let bytes = le32(UInt32(entry.count)) + entry
        var dataStream = DataStream(Data(bytes))
        let flatEntry = try FlatEntry(dataStream: &dataStream)
        XCTAssertEqual(bytes.count, dataStream.position)
        XCTAssertEqual(23, flatEntry.size)
        XCTAssertEqual([0x03, 0x03, 0x03], (flatEntry.entryID as? GeneralEntryID)?.providerData)

        var output = OutputDataStream()
        flatEntry.write(to: &output)
        XCTAssertEqual(bytes, [UInt8](output.data))
        XCTAssertEqual(bytes.count, flatEntry.dataSize)

        var tooBig = DataStream(Data(le32(100) + entry))
        XCTAssertThrowsError(try FlatEntry(dataStream: &tooBig))
    }

    /// Each FlatEntry starts on a 4-byte boundary: the previous entry's size rounded up to a multiple of 4.
    func testFlatEntryListPadding() throws {
        // EntryID sizes 25, 22, 23 and 21 need 3, 2, 1 and 3 bytes of padding.
        let entries = [general(5), general(2), general(3), general(1)]
        func padded(_ entry: [UInt8]) -> [UInt8] {
            return le32(UInt32(entry.count)) + entry + [UInt8](repeating: 0, count: (4 - entry.count % 4) % 4)
        }

        let body = entries.map(padded).flatMap { $0 }
        let withTrailingPad = le32(4) + le32(UInt32(body.count)) + body
        let withoutTrailingPad = le32(4) + le32(UInt32(body.count - 3)) + body.dropLast(3)

        for bytes in [withTrailingPad, withoutTrailingPad] {
            var dataStream = DataStream(Data(bytes))
            let list = try FlatEntryList(dataStream: &dataStream)
            XCTAssertEqual(bytes.count, dataStream.position)
            XCTAssertEqual(4, list.count)
            XCTAssertEqual(UInt32(bytes.count - 8), list.size)
            XCTAssertEqual([25, 22, 23, 21], list.flatEntries.map { $0.size })
            for (flatEntry, entry) in zip(list.flatEntries, entries) {
                XCTAssertEqual(Array(entry[20...]), (flatEntry.entryID as? GeneralEntryID)?.providerData)
            }
        }

        // The list ends before trailing data that isn't part of it.
        let followed = withoutTrailingPad + [0xEE, 0xEE, 0xEE, 0xEE]
        var followedStream = DataStream(Data(followed))
        XCTAssertEqual(4, try FlatEntryList(dataStream: &followedStream).flatEntries.count)
        XCTAssertEqual(withoutTrailingPad.count, followedStream.position)

        // A Size that doesn't match the entries.
        var wrongSize = DataStream(Data(le32(4) + le32(UInt32(body.count - 1)) + body))
        XCTAssertThrowsError(try FlatEntryList(dataStream: &wrongSize))
    }

    func testFlatEntryListOfOneOffs() throws {
        let entry = specOneOff2
        let bytes = le32(2) + le32(UInt32(4 + 172 + 4 + 100)) + le32(172) + entry + le32(100) + specOneOff
        var dataStream = DataStream(Data(bytes))
        let list = try FlatEntryList(dataStream: &dataStream)
        XCTAssertEqual(bytes.count, dataStream.position)
        XCTAssertEqual("user10@szfkuk-dom.exjmple.com", (list.flatEntries[0].entryID as? OneOffEntryID)?.emailAddress)
        XCTAssertEqual("user1@example.com", (list.flatEntries[1].entryID as? OneOffEntryID)?.emailAddress)
    }

    func testFlatEntryListWithHugeCountThrows() {
        var dataStream = DataStream(Data(le32(0xFFFFFFFF) + le32(8) + le32(0) + le32(0)))
        XCTAssertThrowsError(try FlatEntryList(dataStream: &dataStream))
        var tooBig = DataStream(Data(le32(1) + le32(0xFFFFFFF0) + le32(0)))
        XCTAssertThrowsError(try FlatEntryList(dataStream: &tooBig))
    }

    // MARK: - [MS-OXCDATA] 2.5 FlatUID

    func testFlatUID() throws {
        let bytes = Array(UInt8(0)..<UInt8(16))
        var dataStream = DataStream(Data(bytes + [0xFF]))
        XCTAssertEqual(bytes, try FlatUID(dataStream: &dataStream).flatUID)
        XCTAssertEqual(16, dataStream.position)
        var dataStream2 = DataStream(Data(bytes))
        XCTAssertEqual(bytes, try FlatUID_r(dataStream: &dataStream2).flatUID)
        XCTAssertEqual(16, dataStream2.position)
    }

    // MARK: - [MS-OXCDATA] 2.2.1 Folder ID, Message ID and Global Identifier

    func testFolderIDAndMessageID() throws {
        let bytes: [UInt8] = [0x01, 0x00, 0x00, 0x00, 0x00, 0xF0, 0x4E, 0xA6]
        var dataStream = DataStream(Data(bytes))
        let folderID = try FolderID(dataStream: &dataStream)
        XCTAssertEqual(8, dataStream.position)
        XCTAssertEqual(0xA64E_F000_0000_0001, folderID.rawValue)
        XCTAssertEqual(0x0001, folderID.replicaId)
        XCTAssertEqual(0xA6_4E_F0_00_00_00, folderID.globalCounter)

        var dataStream2 = DataStream(Data(bytes))
        let messageID = try MessageID(dataStream: &dataStream2)
        XCTAssertEqual(8, dataStream2.position)
        XCTAssertEqual(0x0001, messageID.replicaId)
        XCTAssertEqual(0xA6_4E_F0_00_00_00, messageID.globalCounter)
    }

    func testGIDAndLongTermID() throws {
        let gidBytes = databaseGuid + [0x01, 0x02, 0x03, 0x04, 0x05, 0x06]
        var dataStream = DataStream(Data(gidBytes + [0x00, 0x00]))
        let gid = try GID(dataStream: &dataStream)
        XCTAssertEqual(22, dataStream.position)
        XCTAssertEqual(guid(databaseGuid), gid.databaseGuid)
        XCTAssertEqual(0x06_05_04_03_02_01, gid.globalCounter)

        var dataStream2 = DataStream(Data(gidBytes + [0x00, 0x00]))
        let longTermID = try LongTermID(dataStream: &dataStream2)
        XCTAssertEqual(24, dataStream2.position)
        XCTAssertEqual(guid(databaseGuid), longTermID.databaseGuid)
        XCTAssertEqual(0x06_05_04_03_02_01, longTermID.globalCounter)
        XCTAssertEqual(0x0000, longTermID.pad)
    }

    // MARK: - [MS-OXCDATA] 2.11.1.4 PtypServerId

    func testServerId() throws {
        let bytes: [UInt8] = [0x01]
            + [0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x2A]
            + [0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x2B]
            + le32(0x00000003)
        var dataStream = DataStream(Data(bytes))
        let serverId = try ServerId(dataStream: &dataStream)
        XCTAssertEqual(21, dataStream.position)
        XCTAssertEqual(0x01, serverId.ours)
        XCTAssertEqual(0x0001, serverId.folderID.replicaId)
        XCTAssertEqual(0x2A00_0000_0000, serverId.folderID.globalCounter)
        XCTAssertEqual(0x0002, serverId.messageID.replicaId)
        XCTAssertEqual(0x2B00_0000_0000, serverId.messageID.globalCounter)
        XCTAssertEqual(0x00000003, serverId.instance)
    }

    // MARK: - [MS-PST] 2.2.2.1 NID and 2.4.3.2 ENTRYID

    func testNID() throws {
        var dataStream = DataStream(Data(le32(0x00200024)))
        let nid = try NID(dataStream: &dataStream)
        XCTAssertEqual(4, dataStream.position)
        XCTAssertEqual(0x00200024, nid.rawValue)
        XCTAssertEqual(.normalMessage, nid.type)
        XCTAssertEqual(0x00010001, nid.nidIndex)

        XCTAssertEqual(.internal, NID.SpecialInternal.messageStore.type)
        XCTAssertEqual(1, NID.SpecialInternal.messageStore.nidIndex)
        XCTAssertEqual(.normalFolder, NID.SpecialInternal.rootFolder.type)
        XCTAssertEqual(.ltp, NID(rawValue: 0x1F).type)
        XCTAssertEqual(.hid, NID(rawValue: 0x20).type)

        // Unassigned nidType values aren't NID_TYPE_INTERNAL.
        for rawType: UInt32 in [0x09, 0x14, 0x1E] {
            let unknown = NID(rawValue: 0x40 | rawType)
            XCTAssertEqual(.unknown, unknown.type)
            XCTAssertEqual(2, unknown.nidIndex)
        }

        let table = NID(type: .recipientTable, nid: nid)
        XCTAssertEqual(0x00200032, table.rawValue)
        XCTAssertEqual(.recipientTable, table.type)
        XCTAssertEqual(nid.nidIndex, table.nidIndex)
        // nidType is 5 bits; .unknown (0xFF) must not overwrite nidIndex.
        XCTAssertEqual(nid.nidIndex, NID(type: .unknown, nid: nid).nidIndex)
    }

    func testENTRYID() throws {
        let bytes = zero + EntryIDFixtures.pstProviderUid + le32(0x00200024)
        var dataStream = DataStream(Data(bytes))
        let entryId = try ENTRYID(dataStream: &dataStream, size: dataStream.count)
        XCTAssertEqual(24, dataStream.position)
        XCTAssertEqual(0x00000000, entryId.rgbFlags)
        XCTAssertEqual(guid(EntryIDFixtures.pstProviderUid), entryId.uid)
        XCTAssertEqual(0x00200024, entryId.nid.rawValue)
        XCTAssertEqual(.normalMessage, entryId.nid.type)

        // A 46-byte Folder EntryID isn't a PST ENTRYID.
        let folder = EntryIDFixtures.folder
        var folderStream = DataStream(Data(folder))
        XCTAssertThrowsError(try ENTRYID(dataStream: &folderStream, size: folder.count))

        // rgbFlags MUST be zero.
        var flagged = bytes
        flagged[0] = 0x01
        var flaggedStream = DataStream(Data(flagged))
        XCTAssertThrowsError(try ENTRYID(dataStream: &flaggedStream, size: flagged.count))

        // Through getEntryID, a PST ENTRYID is a General EntryID.
        let general = try XCTUnwrap(try parse(bytes) as? GeneralEntryID)
        XCTAssertEqual(le32(0x00200024), general.providerData)
    }

    // MARK: - [MS-OXOSFLD] 2.2.5 PidTagAdditionalRenEntryIdsEx

    func testAdditionalRenEntryIdsEx() throws {
        let folder = EntryIDFixtures.folder
        // RSF_PID_TODO_SEARCH: header, entry ID, sentinel, then 2 bytes that DataElementsSize still covers.
        let elements = le16(0x0002) + le16(4) + le32(0)
            + le16(0x0001) + le16(UInt16(folder.count)) + folder
            + le16(0x0000) + le16(0)
            + [0x00, 0x00]
        let todo = le16(0x8004) + le16(UInt16(elements.count)) + elements
        // An unknown PersistID whose elements can't be read: MUST be ignored.
        let unknownElements = le16(0x0002) + le16(2) + [0xAA, 0xBB]
        let unknown = le16(0x8FFF) + le16(UInt16(unknownElements.count)) + unknownElements
        // RSF_PID_RSS_SUBSCRIPTION with an unknown element, ended by the end of DataElements rather than a sentinel.
        let rssElements = le16(0x0003) + le16(3) + [0x01, 0x02, 0x03]
        let rss = le16(0x8001) + le16(UInt16(rssElements.count)) + rssElements
        let sentinel = le16(0x0000) + le16(0)
        let bytes = todo + unknown + rss + sentinel + [0xEE, 0xEE]

        var dataStream = DataStream(Data(bytes))
        let value = try AdditionalRenEntryIdsEx(dataStream: &dataStream, size: bytes.count)
        XCTAssertEqual(bytes.count - 2, dataStream.position)
        XCTAssertEqual(4, value.persistData.count)

        let todoData = value.persistData[0]
        XCTAssertEqual(.todoSearch, todoData.persistID)
        XCTAssertEqual(UInt16(elements.count), todoData.dataElementsSize)
        XCTAssertEqual(3, todoData.dataElements.count)
        XCTAssertEqual(.header, todoData.dataElements[0].elementID)
        XCTAssertEqual(4, todoData.dataElements[0].elementDataSize)
        XCTAssertEqual(0, todoData.dataElements[0].elementData as? UInt32)
        XCTAssertEqual(.entryId, todoData.dataElements[1].elementID)
        XCTAssertEqual(46, todoData.dataElements[1].elementDataSize)
        let folderEntryID = try XCTUnwrap(todoData.dataElements[1].elementData as? FolderEntryID)
        XCTAssertEqual(.privateFolder, folderEntryID.folderType)
        XCTAssertEqual(.sentinel, todoData.dataElements[2].elementID)
        XCTAssertEqual(0, todoData.dataElements[2].elementDataSize)
        XCTAssertNil(todoData.dataElements[2].elementData)

        XCTAssertEqual(.unknown, value.persistData[1].persistID)
        XCTAssertEqual(6, value.persistData[1].dataElementsSize)
        XCTAssertEqual(0, value.persistData[1].dataElements.count)

        XCTAssertEqual(.rssSubscription, value.persistData[2].persistID)
        XCTAssertEqual(1, value.persistData[2].dataElements.count)
        XCTAssertEqual(.unknown, value.persistData[2].dataElements[0].elementID)
        XCTAssertEqual(3, value.persistData[2].dataElements[0].elementDataSize)
        XCTAssertEqual([0x01, 0x02, 0x03], value.persistData[2].dataElements[0].elementData as? [UInt8])

        XCTAssertEqual(.sentinel, value.persistData[3].persistID)
        XCTAssertEqual(0, value.persistData[3].dataElements.count)

        // Without PERSIST_SENTINEL, processing continues to the end of the data.
        let noSentinel = todo + rss
        var noSentinelStream = DataStream(Data(noSentinel))
        let noSentinelValue = try AdditionalRenEntryIdsEx(dataStream: &noSentinelStream, size: noSentinel.count)
        XCTAssertEqual([.todoSearch, .rssSubscription], noSentinelValue.persistData.map { $0.persistID })
        XCTAssertEqual(noSentinel.count, noSentinelStream.position)

        // A known PersistData whose element runs past DataElementsSize is corrupt.
        let overrun = le16(0x8004) + le16(4) + le16(0x0002) + le16(4) + le32(0)
        var overrunStream = DataStream(Data(overrun))
        XCTAssertThrowsError(try AdditionalRenEntryIdsEx(dataStream: &overrunStream, size: overrun.count))

        // DataElementsSize larger than the data.
        let truncated = le16(0x8004) + le16(100) + le16(0x0000) + le16(0)
        var truncatedStream = DataStream(Data(truncated))
        XCTAssertThrowsError(try AdditionalRenEntryIdsEx(dataStream: &truncatedStream, size: truncated.count))
    }

    static var allTests = [
        ("testSpecExampleOneOffEntryIDs", testSpecExampleOneOffEntryIDs),
        ("testSpecExampleWrappedEntryId", testSpecExampleWrappedEntryId),
        ("testGeneralEntryID", testGeneralEntryID),
        ("testGetEntryIDRejectsBadSizes", testGetEntryIDRejectsBadSizes),
        ("testPublicFolderEntryID", testPublicFolderEntryID),
        ("testPrivateFolderEntryID", testPrivateFolderEntryID),
        ("testUnknownProviderEntryIDsOfFolderAndMessageLengthAreGeneral", testUnknownProviderEntryIDsOfFolderAndMessageLengthAreGeneral),
        ("testMessageEntryID", testMessageEntryID),
        ("testStoreObjectTypeValues", testStoreObjectTypeValues),
        ("testMailboxStoreEntryID", testMailboxStoreEntryID),
        ("testPublicStoreEntryID", testPublicStoreEntryID),
        ("testStoreEntryIDWrappedTypeMustMatchStore", testStoreEntryIDWrappedTypeMustMatchStore),
        ("testStoreEntryIDVersionAndFlagMustBeZero", testStoreEntryIDVersionAndFlagMustBeZero),
        ("testStoreEntryIDV2AndV3", testStoreEntryIDV2AndV3),
        ("testPSTStoreEntryIDs", testPSTStoreEntryIDs),
        ("testNNTPNewsgroupFolderEntryID", testNNTPNewsgroupFolderEntryID),
        ("testOneOffEntryIDFlags", testOneOffEntryIDFlags),
        ("testOneOffEntryIDMustFillItsSize", testOneOffEntryIDMustFillItsSize),
        ("testAddressBookEntryID", testAddressBookEntryID),
        ("testContactAddressEntryID", testContactAddressEntryID),
        ("testPersonalDistributionListEntryID", testPersonalDistributionListEntryID),
        ("testContactAddressEntryIDTrailingBytes", testContactAddressEntryIDTrailingBytes),
        ("testWrappedEntryIdTypes", testWrappedEntryIdTypes),
        ("testEntryList", testEntryList),
        ("testEntryListWithHugeCountThrows", testEntryListWithHugeCountThrows),
        ("testFlatEntry", testFlatEntry),
        ("testFlatEntryListPadding", testFlatEntryListPadding),
        ("testFlatEntryListOfOneOffs", testFlatEntryListOfOneOffs),
        ("testFlatEntryListWithHugeCountThrows", testFlatEntryListWithHugeCountThrows),
        ("testFlatUID", testFlatUID),
        ("testFolderIDAndMessageID", testFolderIDAndMessageID),
        ("testGIDAndLongTermID", testGIDAndLongTermID),
        ("testServerId", testServerId),
        ("testNID", testNID),
        ("testENTRYID", testENTRYID),
        ("testAdditionalRenEntryIdsEx", testAdditionalRenEntryIdsEx),
    ]
}
