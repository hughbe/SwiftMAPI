//
//  ValueAndRuleSpecTests.swift
//
//
//  Property values, restrictions, rules and search folder definitions checked against the field
//  tables and protocol examples in [MS-OXCDATA], [MS-OXORULE] and [MS-OXOSRCH].
//

import DataStream
import Foundation
import WindowsDataTypes
import XCTest
@testable import MAPI

final class ValueAndRuleSpecTests: XCTestCase {
    // MARK: - Encoding helpers

    private static func hex(_ string: String) -> [UInt8] {
        let digits = Array(string.filter { !$0.isWhitespace })
        precondition(digits.count % 2 == 0)
        return stride(from: 0, to: digits.count, by: 2).map { UInt8(String(digits[$0...$0 + 1]), radix: 16)! }
    }

    private static func le16(_ value: UInt16) -> [UInt8] {
        return [UInt8(value & 0xFF), UInt8(value >> 8)]
    }

    private static func le32(_ value: UInt32) -> [UInt8] {
        return (0..<4).map { UInt8((value >> ($0 * 8)) & 0xFF) }
    }

    private static func le64(_ value: UInt64) -> [UInt8] {
        return (0..<8).map { UInt8((value >> ($0 * 8)) & 0xFF) }
    }

    /// UTF-16LE with a two-byte terminator.
    private static func unicode(_ value: String) -> [UInt8] {
        return value.utf16.flatMap { [UInt8($0 & 0xFF), UInt8($0 >> 8)] } + [0x00, 0x00]
    }

    /// 8-bit with a one-byte terminator.
    private static func ascii(_ value: String) -> [UInt8] {
        return Array(value.utf8) + [0x00]
    }

    /// A COUNT field: 2 bytes in standard (ROP) buffers, 4 bytes in extended rules.
    private static func count(_ value: Int, standard: Bool) -> [UInt8] {
        return standard ? le16(UInt16(value)) : le32(UInt32(value))
    }

    private static func tag(_ type: UInt16, _ id: UInt16) -> [UInt8] {
        return le16(type) + le16(id)
    }

    private static let guidBytesLE: [UInt8] = [0x08, 0x20, 0x06, 0x00, 0x00, 0x00, 0x00, 0x00, 0xC0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x46]
    private static let commonGuid = GUID(0x00062008, 0x0000, 0x0000, [0xC0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x46])

    private func value(_ bytes: [UInt8], _ type: PropertyType, standard: Bool, file: StaticString = #filePath, line: UInt = #line) throws -> Any? {
        var dataStream = DataStream(bytes)
        let result = try PropertyValue(dataStream: &dataStream, type: type, standard: standard).propertyValue?.payload
        XCTAssertEqual(0, dataStream.remainingCount, "unconsumed bytes", file: file, line: line)
        return result
    }

    private func restriction(_ bytes: [UInt8], standard: Bool, file: StaticString = #filePath, line: UInt = #line) throws -> Restriction {
        var dataStream = DataStream(bytes)
        let result = try Restriction(dataStream: &dataStream, standard: standard)
        XCTAssertEqual(0, dataStream.remainingCount, "unconsumed bytes", file: file, line: line)
        return result
    }

    private func ruleAction(_ bytes: [UInt8], standard: Bool, file: StaticString = #filePath, line: UInt = #line) throws -> RuleAction {
        var dataStream = DataStream(bytes)
        let result = try RuleAction(dataStream: &dataStream, standard: standard)
        XCTAssertEqual(0, dataStream.remainingCount, "unconsumed bytes", file: file, line: line)
        return result
    }

    /// An ActionBlock: ActionLength (COUNT) covers ActionType, ActionFlavor, ActionFlags and ActionData.
    private static func block(standard: Bool, type: UInt8, flavor: UInt32 = 0, flags: UInt32 = 0, data: [UInt8], padding: Int = 0) -> [UInt8] {
        let body: [UInt8] = EntryIDFixtures.concat(
            [type], le32(flavor), le32(flags), data, [UInt8](repeating: 0xEE, count: padding)
        )
        return count(body.count, standard: standard) + body
    }

    private struct MockStorage: MessageStorage {
        var properties: [UInt16: Any]

        func getProperty<T>(id: UInt16) -> T? {
            return properties[id] as? T
        }

        func getProperty<T>(name: NamedProperty) -> T? {
            return nil
        }
    }

    /// [MS-OXCDATA] 2.11.1: integer properties are signed, and the accessors return them so. Flags and
    /// enumerations take the value's bits, so a flag in the top bit survives.
    func testAccessorsReturnSignedIntegers() {
        let storage = MockStorage(properties: [
            PropertyId.tagMessageSize.rawValue: Int32(-5),
            PropertyId.tagMessageFlags.rawValue: Int32(bitPattern: 0x80000009),
            PropertyId.tagReplChangenum.rawValue: Int64(-1),
            PropertyId.tagFormHostMap.rawValue: [Int32(1), Int32(-1)],
            PropertyId.tagImportance.rawValue: Int32(2),
        ])
        XCTAssertEqual(-5, storage.messageSize)
        XCTAssertEqual(MessageFlags(rawValue: Int32(bitPattern: 0x80000009)), storage.messageFlags)
        XCTAssertEqual(true, storage.messageFlags?.contains(.read))
        XCTAssertEqual(-1, storage.replChangenum)
        XCTAssertEqual([1, -1], storage.formHostMap)
        XCTAssertEqual(.high, storage.importance)

        // Enumerations and flag sets are backed by the property's own type, so the spec's -1 values
        // ([MS-OXCMSG] 2.2.1.11, [MS-OXCSPAM] 2.2.1.4) are their raw values.
        let minusOne = MockStorage(properties: [
            PropertyId.tagPriority.rawValue: Int32(-1),
            PropertyId.tagJunkThreshold.rawValue: Int32(-1),
        ])
        XCTAssertEqual(.notUrgent, minusOne.priority)
        XCTAssertEqual(-1, MessagePriority.notUrgent.rawValue)
        XCTAssertEqual(.noSpamFiltering, minusOne.junkThreshold)

        // An unsigned value isn't a PtypInteger32 value, so the accessors don't take it.
        XCTAssertNil(MockStorage(properties: [PropertyId.tagMessageSize.rawValue: UInt32(5)]).messageSize)
    }

    /// [MS-OXORULE] 2.2.6.8 and [MS-OXOMSG] 2.2.3.10: both properties are PtypServerId. A store gives a ServerId, or its bytes
    /// with or without their COUNT; a client-defined value (Ours 0x00) isn't a ServerId.
    func testServerIdAccessors() throws {
        // Ours, then a FolderID and a MessageID (each a 2-byte replica ID and 6-byte counter), then the instance. Built in
        // steps: Swift 5.9 can't type-check one long expression of arrays in reasonable time.
        let folderId: [UInt8] = Self.le16(0x0001) + [0x00, 0x00, 0x00, 0x00, 0x12, 0x34]
        let messageId: [UInt8] = Self.le16(0x0002) + [0x00, 0x00, 0x00, 0x00, 0x56, 0x78]
        var serverId: [UInt8] = [0x01]
        serverId += folderId
        serverId += messageId
        serverId += Self.le32(7)
        let counted: [UInt8] = Self.le16(UInt16(serverId.count)) + serverId
        var dataStream = DataStream(serverId)
        let decoded = try ServerId(dataStream: &dataStream)

        for id in [PropertyId.tagSentMailSvrEID.rawValue, PropertyId.tagDeferredActionMessageOriginalEntryId.rawValue] {
            let values: [Any] = [decoded, Data(serverId), Data(counted)]
            for value in values {
                let storage = MockStorage(properties: [id: value])
                let result = try XCTUnwrap(id == PropertyId.tagSentMailSvrEID.rawValue
                                           ? storage.sentMailSvrEID : storage.deferredActionMessageOriginalEntryId)
                XCTAssertEqual(0x0001, result.folderID.replicaId)
                XCTAssertEqual(0x0002, result.messageID.replicaId)
                XCTAssertEqual(7, result.instance)
            }

            XCTAssertNil(MockStorage(properties: [id: Data([0x00, 0xAB, 0xCD])]).sentMailSvrEID)
            XCTAssertNil(MockStorage(properties: [id: Data(serverId.dropLast())]).deferredActionMessageOriginalEntryId)
        }
    }

    // MARK: - [MS-OXCDATA] 2.6 Property Name Structures

    func testPropertyNameIdentifiedByLID() throws {
        var dataStream = DataStream([0x00] + Self.guidBytesLE + Self.le32(0x8233))
        let name = try PropertyName(dataStream: &dataStream)
        XCTAssertEqual(.identifiedByLIDField, name.kind)
        XCTAssertEqual(Self.guidBytesLE, name.guid.flatUID)
        XCTAssertEqual(0x8233, name.lid)
        XCTAssertNil(name.nameSize)
        XCTAssertNil(name.name)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    func testPropertyNameIdentifiedByName() throws {
        let nameBytes = Self.unicode("Keywords")
        var dataStream = DataStream(EntryIDFixtures.concat([0x01], Self.guidBytesLE, [UInt8(nameBytes.count)], nameBytes))
        let name = try PropertyName(dataStream: &dataStream)
        XCTAssertEqual(.identifiedByNameField, name.kind)
        XCTAssertEqual(Self.guidBytesLE, name.guid.flatUID)
        XCTAssertNil(name.lid)
        XCTAssertEqual(18, name.nameSize)
        XCTAssertEqual("Keywords", name.name)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    func testPropertyNameWithNoAssociatedField() throws {
        var dataStream = DataStream([0xFF] + Self.guidBytesLE)
        let name = try PropertyName(dataStream: &dataStream)
        XCTAssertEqual(.noAssociatedField, name.kind)
        XCTAssertNil(name.lid)
        XCTAssertNil(name.nameSize)
        XCTAssertNil(name.name)
        XCTAssertEqual(0, dataStream.remainingCount)

        var badKind = DataStream([0x02] + Self.guidBytesLE)
        XCTAssertThrowsError(try PropertyName(dataStream: &badKind))
    }

    func testPropertyName_r() throws {
        var dataStream = DataStream(Self.guidBytesLE + Self.le32(0) + Self.le32(0x8501))
        let name = try PropertyName_r(dataStream: &dataStream)
        XCTAssertEqual(Self.guidBytesLE, name.guid.flatUID)
        XCTAssertEqual(0, name.reserved)
        XCTAssertEqual(0x8501, name.lid)
        XCTAssertEqual(0, dataStream.remainingCount)

        var reserved = DataStream(Self.guidBytesLE + Self.le32(1) + Self.le32(0x8501))
        XCTAssertThrowsError(try PropertyName_r(dataStream: &reserved))
    }

    // MARK: - [MS-OXCDATA] 2.9 PropertyTag Structure

    func testPropertyTagIsTypeThenId() throws {
        var dataStream = DataStream(Self.tag(0x001F, 0x0037))
        let tag = try PropertyTag(dataStream: &dataStream)
        XCTAssertEqual(.string, tag.type)
        XCTAssertEqual(0x0037, tag.id)
        XCTAssertEqual(0, dataStream.remainingCount)

        var output = OutputDataStream()
        tag.write(to: &output)
        XCTAssertEqual(Data(Self.tag(0x001F, 0x0037)), output.data)
    }

    // MARK: - [MS-OXCDATA] 2.11 Property Values

    func testFixedSizePropertyValues() throws {
        for standard in [true, false] {
            XCTAssertEqual(-2, try value([0xFE, 0xFF], .integer16, standard: standard) as? Int16)
            XCTAssertEqual(0x12345678, try value(Self.le32(0x12345678), .integer32, standard: standard) as? Int32)
            XCTAssertEqual(1.5, try value(Self.le32(Float(1.5).bitPattern), .floating32, standard: standard) as? Float)
            XCTAssertEqual(-2.25, try value(Self.le64(Double(-2.25).bitPattern), .floating64, standard: standard) as? Double)
            // PtypFloatingTime is 8 bytes. Date(floatingTime:) is not implemented yet and returns nil, so only the size is checked.
            _ = try value(Self.le64(Double(1.5).bitPattern), .floatingTime, standard: standard)
            XCTAssertEqual(0x80004005, try value(Self.le32(0x80004005), .errorCode, standard: standard) as? UInt32)
            XCTAssertEqual(true, try value([0x01], .boolean, standard: standard) as? Bool)
            XCTAssertEqual(false, try value([0x00], .boolean, standard: standard) as? Bool)
            XCTAssertEqual(0x0102030405060708, try value(Self.le64(0x0102030405060708), .integer64, standard: standard) as? Int64)
            // [MS-OXCDATA] 2.11.1: PtypInteger16, PtypInteger32 and PtypInteger64 are signed.
            XCTAssertEqual(-2, try value(Self.le32(0xFFFFFFFE), .integer32, standard: standard) as? Int32)
            XCTAssertEqual(Int64.min, try value(Self.le64(0x8000000000000000), .integer64, standard: standard) as? Int64)
            XCTAssertEqual("IPM.Note", (try value(Self.ascii("IPM.Note"), .string8, standard: standard) as? String8)?.string)
            XCTAssertEqual("Project X", try value(Self.unicode("Project X"), .string, standard: standard) as? String)
            XCTAssertEqual(FILETIME(dwLowDateTime: 0xD53E8000, dwHighDateTime: 0x01D9A1B2).date,
                           try value(Self.le32(0xD53E8000) + Self.le32(0x01D9A1B2), .time, standard: standard) as? Date)
            XCTAssertEqual(Self.commonGuid, try value(Self.guidBytesLE, .guid, standard: standard) as? GUID)
            XCTAssertNil(try value([], .null, standard: standard))
        }
    }

    /// Values whose payloads share a Swift type are still told apart by their case.
    func testValuesAreTheCaseForTheirType() throws {
        func typedValue(_ bytes: [UInt8], _ type: PropertyType) throws -> PropertyValue.Value? {
            var dataStream = DataStream(bytes)
            return try PropertyValue(dataStream: &dataStream, type: type, standard: true).propertyValue
        }

        guard case let .string8(string8)? = try typedValue(Self.ascii("IPM.Note"), .string8), string8.string == "IPM.Note" else {
            return XCTFail("expected string8")
        }
        guard case .string("IPM.Note") = try typedValue(Self.unicode("IPM.Note"), .string) else { return XCTFail("expected string") }
        guard case .currency(-1.5) = try typedValue(Self.le64(UInt64(bitPattern: -15_000)), .currency) else { return XCTFail("expected currency") }
        guard case .floating64(-2.25) = try typedValue(Self.le64(Double(-2.25).bitPattern), .floating64) else { return XCTFail("expected floating64") }
        // Outside the range OLE Automation allows, so the case is kept but its date is nil.
        guard case .floatingTime(nil) = try typedValue(Self.le64(Double.infinity.bitPattern), .floatingTime) else { return XCTFail("expected floatingTime") }

        let serverId: [UInt8] = EntryIDFixtures.concat(
            [0x01], Self.le64(0x0000_0000_1234_0001), Self.le64(0x0000_0000_5678_0001), Self.le32(0)
        )
        guard case .serverId = try typedValue(Self.le16(21) + serverId, .serverId) else { return XCTFail("expected serverId") }
        guard case .clientServerId(Data([0x00, 0xAB, 0xCD])) = try typedValue(Self.le16(3) + [0x00, 0xAB, 0xCD], .serverId) else { return XCTFail("expected clientServerId") }

        guard case .restriction(let restriction) = try typedValue([0x02, 0x08] + Self.tag(0x0003, 0x0E07), .restriction),
              case .not(let not) = restriction.packet,
              case .exist(let exist) = not.restriction.packet else {
            return XCTFail("expected NOT(EXIST)")
        }
        XCTAssertEqual(0x0E07, exist.propTag.id)
        XCTAssertNil(try typedValue([], .null))
    }

    /// PtypCurrency is a signed 64-bit integer scaled by 10,000.
    func testCurrencyIsSigned() throws {
        XCTAssertEqual(-1.5, try value(Self.le64(UInt64(bitPattern: -15_000)), .currency, standard: true) as? Double)
        XCTAssertEqual(12.3456, try value(Self.le64(123_456), .currency, standard: false) as? Double)
        XCTAssertEqual([-0.0001, 1], try value(Self.le32(2) + Self.le64(UInt64(bitPattern: -1)) + Self.le64(10_000), .multipleCurrency, standard: true) as? [Double])
    }

    /// PtypBinary byte counts are 16 bits wide in ROP buffers and 32 bits wide in extended rules.
    func testBinaryCountWidth() throws {
        XCTAssertEqual(Data([0xAA, 0xBB, 0xCC]), try value(Self.le16(3) + [0xAA, 0xBB, 0xCC], .binary, standard: true) as? Data)
        XCTAssertEqual(Data([0xAA, 0xBB, 0xCC]), try value(Self.le32(3) + [0xAA, 0xBB, 0xCC], .binary, standard: false) as? Data)
        XCTAssertEqual(Data(), try value(Self.le16(0), .binary, standard: true) as? Data)
    }

    /// PtypMultiple value counts are 32 bits wide in ROP buffers as well as in extended rules ([MS-OXCDATA] 2.11.1, 2.11.1.1).
    func testMultipleValueCountsAre32Bits() throws {
        for standard in [true, false] {
            XCTAssertEqual([1, -1], try value(Self.le32(2) + Self.le16(1) + Self.le16(0xFFFF), .multipleInteger16, standard: standard) as? [Int16])
            XCTAssertEqual([7, 8], try value(Self.le32(2) + Self.le32(7) + Self.le32(8), .multipleInteger32, standard: standard) as? [Int32])
            XCTAssertEqual([0.5], try value(Self.le32(1) + Self.le32(Float(0.5).bitPattern), .multipleFloating32, standard: standard) as? [Float])
            XCTAssertEqual([0.25, 4], try value(Self.le32(2) + Self.le64(Double(0.25).bitPattern) + Self.le64(Double(4).bitPattern), .multipleFloating64, standard: standard) as? [Double])
            _ = try value(Self.le32(2) + Self.le64(Double(2).bitPattern) + Self.le64(Double(3).bitPattern), .multipleFloatingTime, standard: standard)
            XCTAssertEqual([9], try value(Self.le32(1) + Self.le64(9), .multipleInteger64, standard: standard) as? [Int64])
            XCTAssertEqual(["a", "bc"], (try value(Self.le32(2) + Self.ascii("a") + Self.ascii("bc"), .multipleString8, standard: standard) as? [String8])?.map(\.string))
            XCTAssertEqual(["é", ""], try value(Self.le32(2) + Self.unicode("é") + Self.unicode(""), .multipleString, standard: standard) as? [String])
            XCTAssertEqual([FILETIME(dwLowDateTime: 1, dwHighDateTime: 2).date], try value(Self.le32(1) + Self.le32(1) + Self.le32(2), .multipleTime, standard: standard) as? [Date])
            XCTAssertEqual([Self.commonGuid, Self.commonGuid], try value(Self.le32(2) + Self.guidBytesLE + Self.guidBytesLE, .multipleGuid, standard: standard) as? [GUID])
            XCTAssertEqual([], try value(Self.le32(0), .multipleInteger32, standard: standard) as? [UInt32])

            // Each PtypBinary inside a PtypMultipleBinary has its own COUNT byte count.
            let binaries: [UInt8] = EntryIDFixtures.concat(
                Self.le32(2), Self.count(2, standard: standard), [0x01, 0x02], Self.count(0, standard: standard)
            )
            XCTAssertEqual([Data([0x01, 0x02]), Data()], try value(binaries, .multipleBinary, standard: standard) as? [Data])
        }
    }

    /// PtypServerId: a COUNT field followed by a structure as specified in [MS-OXCDATA] 2.11.1.4.
    func testServerIdValue() throws {
        let serverId: [UInt8] = EntryIDFixtures.concat(
            [0x01], Self.le64(0x0000_0000_1234_0001), Self.le64(0x0000_0000_5678_0001), Self.le32(0)
        )
        for standard in [true, false] {
            let result = try XCTUnwrap(try value(Self.count(21, standard: standard) + serverId, .serverId, standard: standard) as? ServerId)
            XCTAssertEqual(0x01, result.ours)
            XCTAssertEqual(0x0000_0000_1234_0001, result.folderID.rawValue)
            XCTAssertEqual(0x0001, result.folderID.replicaId)
            XCTAssertEqual(0x0000_0000_5678_0001, result.messageID.rawValue)
            XCTAssertEqual(0, result.instance)
        }

        // Ours = 0x00: a client-defined value of any size, kept as bytes.
        XCTAssertEqual(Data([0x00, 0xAB, 0xCD]), try value(Self.le16(3) + [0x00, 0xAB, 0xCD], .serverId, standard: true) as? Data)

        // Ours = 0x01 promises the 21-byte structure, so the COUNT has to match it.
        var tooLong = DataStream(Self.le16(22) + serverId + [0x00])
        XCTAssertThrowsError(try PropertyValue(dataStream: &tooLong, type: .serverId, standard: true))
        var tooShort = DataStream(Self.le16(20) + serverId.prefix(20))
        XCTAssertThrowsError(try PropertyValue(dataStream: &tooShort, type: .serverId, standard: true))
    }

    func testRestrictionValue() throws {
        let result = try XCTUnwrap(try value([0x08] + Self.tag(0x0003, 0x0E07), .restriction, standard: true) as? Restriction)
        XCTAssertEqual(.exist, result.restrictType)
        XCTAssertEqual(0x0E07, (result.packet.payload as? Restriction.ExistRestriction)?.propTag.id)
    }

    /// A PtypRuleAction value is one RuleAction structure: its NoOfActions field is the count ([MS-OXORULE] 4.1.1).
    func testRuleActionValueIsOneRuleAction() throws {
        for standard in [true, false] {
            let bytes = Self.count(2, standard: standard)
                + Self.block(standard: standard, type: 0x0A, data: [])
                + Self.block(standard: standard, type: 0x0B, data: [])
            let result = try XCTUnwrap(try value(bytes, .ruleAction, standard: standard) as? RuleAction)
            XCTAssertEqual(2, result.noOfActions)
            XCTAssertEqual([.delete, .markAsRead], result.actionBlocks.map { $0.actionType })
        }
    }

    func testValuesOfUnknownSizeThrow() {
        var unknown = DataStream([0x01, 0x02])
        XCTAssertThrowsError(try PropertyValue(dataStream: &unknown, type: .unknown, standard: true))
        var object = DataStream([0x01, 0x02])
        XCTAssertThrowsError(try PropertyValue(dataStream: &object, type: .objectOrEmbeddedTable, standard: true))
    }

    func testTypedAndTaggedPropertyValues() throws {
        var typed = DataStream(Self.le16(0x0102) + Self.le16(2) + [0x05, 0x06])
        let typedValue = try TypedPropertyValue(dataStream: &typed, standard: true)
        XCTAssertEqual(.binary, typedValue.propertyType)
        XCTAssertEqual(Data([0x05, 0x06]), typedValue.propertyValue.propertyValue?.payload as? Data)
        XCTAssertEqual(0, typed.remainingCount)

        var typedExtended = DataStream(Self.le16(0x0102) + Self.le32(2) + [0x05, 0x06])
        let typedExtendedValue = try TypedPropertyValue(dataStream: &typedExtended, standard: false)
        XCTAssertEqual(Data([0x05, 0x06]), typedExtendedValue.propertyValue.propertyValue?.payload as? Data)
        XCTAssertEqual(0, typedExtended.remainingCount)

        var tagged = DataStream(Self.tag(0x0003, 0x6676) + Self.le32(10))
        let taggedValue = try TaggedPropertyValue(dataStream: &tagged, standard: true)
        XCTAssertEqual(.integer32, taggedValue.propertyTag.type)
        XCTAssertEqual(0x6676, taggedValue.propertyTag.id)
        XCTAssertEqual(10, taggedValue.propertyValue.propertyValue?.payload as? Int32)
        XCTAssertEqual(0, tagged.remainingCount)
    }

    func testPropertyValue_r() throws {
        var dataStream = DataStream(Self.tag(0x001E, 0x3001) + Self.le32(0) + Self.ascii("Bob"))
        let result = try PropertyValue_r(dataStream: &dataStream)
        XCTAssertEqual(.string8, result.propertyTag.type)
        XCTAssertEqual(0x3001, result.propertyTag.id)
        XCTAssertEqual(0, result.reserved)
        XCTAssertEqual("Bob", (result.propertyValue.propertyValue?.payload as? String8)?.string)
        XCTAssertEqual(0, dataStream.remainingCount)

        var reserved = DataStream(Self.tag(0x001E, 0x3001) + Self.le32(1) + Self.ascii("Bob"))
        XCTAssertThrowsError(try PropertyValue_r(dataStream: &reserved))
    }

    // MARK: - [MS-OXORULE] 4.1.1 RopModifyRules example

    /// The eight TaggedPropertyValue structures of the RuleData in [MS-OXORULE] 4.1.1, from offset 0x0009 to the end.
    private static let modifyRulesExampleProperties = hex("""
    1f008266500072006f006a00650063007400200058000000030076660a0000000300776601000000fd00796603010001001f0037001f00370050007200
    6f006a00650063007400200058000000fe0080660100d00001000000000000000001ad000000000038a1bb1005e5101aa1bb08002b2a56c20000454d534d
    44422e444c4c00000000000000001b55fa20aa6611cb9bc800aa002fc45a0c0000004f4c4558444f473132002f6f3d46697273744f7267616e697a617469
    6f6e2f6f753d45786368616e67652041646d696e6973747261746976652047726f7570202846594449424f484632335350444c54292f636e3d5265636970
    69656e74732f636e3d74657272796d61684431322d3100150001040000000172000c0000000000000000000000001f008166520075006c0065004f007200
    670061006e0069007a006500720000000300836600000000020184661000010000000100000055555555d144e340
    """)

    func testModifyRulesExample() throws {
        var dataStream = DataStream(Self.modifyRulesExampleProperties)
        var properties: [TaggedPropertyValue] = []
        for _ in 0..<8 {
            properties.append(try TaggedPropertyValue(dataStream: &dataStream, standard: true))
        }
        XCTAssertEqual(0, dataStream.remainingCount)

        XCTAssertEqual([0x6682, 0x6676, 0x6677, 0x6679, 0x6680, 0x6681, 0x6683, 0x6684], properties.map { $0.propertyTag.id })
        XCTAssertEqual([.string, .integer32, .integer32, .restriction, .ruleAction, .string, .integer32, .binary], properties.map { $0.propertyTag.type })

        XCTAssertEqual("Project X", properties[0].propertyValue.propertyValue?.payload as? String)
        XCTAssertEqual(10, properties[1].propertyValue.propertyValue?.payload as? Int32)
        XCTAssertEqual(1, properties[2].propertyValue.propertyValue?.payload as? Int32)

        // RES_CONTENT, FL_SUBSTRING | FL_IGNORECASE, PidTagSubject contains "Project X".
        let condition = try XCTUnwrap(properties[3].propertyValue.propertyValue?.payload as? Restriction)
        XCTAssertEqual(.content, condition.restrictType)
        let content = try XCTUnwrap(condition.packet.payload as? Restriction.ContentRestriction)
        XCTAssertEqual(.substring, content.fuzzyLevelLow)
        XCTAssertEqual(.ignoreCase, content.fuzzyLevelHigh)
        XCTAssertEqual(.string, content.propertyTag.type)
        XCTAssertEqual(0x0037, content.propertyTag.id)
        XCTAssertEqual(.string, content.taggedValue.propertyTag.type)
        XCTAssertEqual(0x0037, content.taggedValue.propertyTag.id)
        XCTAssertEqual("Project X", content.taggedValue.propertyValue.propertyValue?.payload as? String)

        // One OP_MOVE action, 0xD0 bytes long, to a folder in this store.
        let actions = try XCTUnwrap(properties[4].propertyValue.propertyValue?.payload as? RuleAction)
        XCTAssertEqual(1, actions.noOfActions)
        XCTAssertEqual(1, actions.actionBlocks.count)
        let move = actions.actionBlocks[0]
        XCTAssertTrue(move.standard)
        XCTAssertEqual(0xD0, move.actionLength)
        XCTAssertEqual(.move, move.actionType)
        XCTAssertEqual([], move.actionFlavor)
        XCTAssertEqual(0, move.actionFlags)
        let moveData = try XCTUnwrap(move.actionData?.payload as? ActionBlock.MoveCopyActionDataStandard)
        XCTAssertEqual(0x01, moveData.folderInThisStore)
        XCTAssertEqual(0xAD, moveData.storeEIDSize)
        XCTAssertNil(moveData.storeEID)
        XCTAssertEqual(0x15, moveData.folderEIDSize)
        let serverEid = try XCTUnwrap(moveData.folderEID.payload as? ServerEid)
        XCTAssertEqual(0x01, serverEid.ours)
        XCTAssertEqual(0x0C00_7201_0000_0004, serverEid.folderId.rawValue)
        XCTAssertEqual(0, serverEid.messageId)
        XCTAssertEqual(0, serverEid.instance)

        XCTAssertEqual("RuleOrganizer", properties[5].propertyValue.propertyValue?.payload as? String)
        XCTAssertEqual(0, properties[6].propertyValue.propertyValue?.payload as? Int32)
        XCTAssertEqual(Data(Self.hex("01000000 01000000 55555555 d144e340")), properties[7].propertyValue.propertyValue?.payload as? Data)
    }

    func testRuleAccessorsReadTheExample() throws {
        let condition = Self.hex("03010001001f0037001f003700") + Self.unicode("Project X")
        let actions = Array(Self.modifyRulesExampleProperties[0x56 - 0x09 + 4..<0x12E - 0x09])
        XCTAssertEqual(212, actions.count)

        let storage = MockStorage(properties: [
            PropertyId.tagRuleCondition.rawValue: Data(condition),
            PropertyId.tagRuleActions.rawValue: Data(actions)
        ])
        XCTAssertEqual(.content, storage.ruleCondition?.restrictType)
        let ruleActions = try XCTUnwrap(storage.ruleActions)
        XCTAssertEqual(1, ruleActions.noOfActions)
        XCTAssertEqual(.move, ruleActions.actionBlocks.first?.actionType)
        XCTAssertEqual(0xD0, ruleActions.actionBlocks.first?.actionLength)

        // A store that hands back the parsed value.
        let parsed = MockStorage(properties: [PropertyId.tagRuleActions.rawValue: ruleActions])
        XCTAssertEqual(1, parsed.ruleActions?.actionBlocks.count)
    }

    // MARK: - [MS-OXCDATA] 2.12 Restrictions

    func testAndOrCountWidths() throws {
        let exist: [UInt8] = [0x08] + Self.tag(0x0003, 0x0E07)
        for standard in [true, false] {
            let and = try restriction(EntryIDFixtures.concat([0x00], Self.count(2, standard: standard), exist, exist), standard: standard)
            XCTAssertEqual(.and, and.restrictType)
            let andPacket = try XCTUnwrap(and.packet.payload as? Restriction.AndRestriction)
            XCTAssertEqual(2, andPacket.restrictCount)
            XCTAssertEqual([.exist, .exist], andPacket.restricts.map { $0.restrictType })

            let or = try restriction([0x01] + Self.count(1, standard: standard) + exist, standard: standard)
            XCTAssertEqual(.or, or.restrictType)
            let orPacket = try XCTUnwrap(or.packet.payload as? Restriction.OrRestriction)
            XCTAssertEqual(1, orPacket.restrictCount)
            XCTAssertEqual(.exist, orPacket.restricts.first?.restrictType)

            let empty = try restriction([0x00] + Self.count(0, standard: standard), standard: standard)
            XCTAssertEqual(0, (empty.packet.payload as? Restriction.AndRestriction)?.restricts.count)
        }
    }

    func testNotRestriction() throws {
        let not = try restriction([0x02, 0x08] + Self.tag(0x000B, 0x3FE3), standard: true)
        XCTAssertEqual(.not, not.restrictType)
        let inner = try XCTUnwrap((not.packet.payload as? Restriction.NotRestriction)?.restriction)
        XCTAssertEqual(.exist, inner.restrictType)
        XCTAssertEqual(.boolean, (inner.packet.payload as? Restriction.ExistRestriction)?.propTag.type)
        XCTAssertEqual(0x3FE3, (inner.packet.payload as? Restriction.ExistRestriction)?.propTag.id)
    }

    func testContentRestriction() throws {
        for standard in [true, false] {
            let bytes: [UInt8] = EntryIDFixtures.concat(
                [0x03], Self.le16(0x0002), Self.le16(0x0005), Self.tag(0x0102, 0x0FFF), Self.tag(0x0102, 0x0FFF),
                Self.count(2, standard: standard), [0x12, 0x34]
            )
            let result = try restriction(bytes, standard: standard)
            let content = try XCTUnwrap(result.packet.payload as? Restriction.ContentRestriction)
            XCTAssertEqual(.prefix, content.fuzzyLevelLow)
            XCTAssertEqual([.ignoreCase, .loose], content.fuzzyLevelHigh)
            XCTAssertEqual(.binary, content.propertyTag.type)
            XCTAssertEqual(0x0FFF, content.propertyTag.id)
            XCTAssertEqual(.binary, content.taggedValue.propertyTag.type)
            XCTAssertEqual(Data([0x12, 0x34]), content.taggedValue.propertyValue.propertyValue?.payload as? Data)
        }

        var badFuzzyLevel = DataStream(EntryIDFixtures.concat([0x03], Self.le16(0x0003), Self.le16(0), Self.tag(0x001F, 0x0037), Self.tag(0x001F, 0x0037), Self.unicode("x")))
        XCTAssertThrowsError(try Restriction(dataStream: &badFuzzyLevel, standard: true))
    }

    func testPropertyRestriction() throws {
        for standard in [true, false] {
            let bytes: [UInt8] = EntryIDFixtures.concat(
                [0x04, 0x05], Self.tag(0x0003, 0x0036), Self.tag(0x0003, 0x0036), Self.le32(2)
            )
            let result = try restriction(bytes, standard: standard)
            XCTAssertEqual(.property, result.restrictType)
            let property = try XCTUnwrap(result.packet.payload as? Restriction.PropertyRestriction)
            XCTAssertEqual(.notEqualTo, property.relOp)
            XCTAssertEqual(.integer32, property.propTag.type)
            XCTAssertEqual(0x0036, property.propTag.id)
            XCTAssertEqual(0x0036, property.taggedValue.propertyTag.id)
            XCTAssertEqual(2, property.taggedValue.propertyValue.propertyValue?.payload as? Int32)

            // A multivalue comparand: its value count is 32 bits wide whatever the context.
            let multi: [UInt8] = EntryIDFixtures.concat(
                [0x04, 0x64], Self.tag(0x101F, 0x8001), Self.tag(0x101F, 0x8001), Self.le32(1), Self.unicode("a")
            )
            let multiResult = try XCTUnwrap(try restriction(multi, standard: standard).packet.payload as? Restriction.PropertyRestriction)
            XCTAssertEqual(.memberOfDistributionList, multiResult.relOp)
            XCTAssertEqual(["a"], multiResult.taggedValue.propertyValue.propertyValue?.payload as? [String])
        }
    }

    func testComparePropertiesBitMaskSizeAndExistRestrictions() throws {
        let compare = try XCTUnwrap(try restriction([0x05, 0x01] + Self.tag(0x0040, 0x0E06) + Self.tag(0x0040, 0x0039), standard: true).packet.payload as? Restriction.ComparePropertiesRestriction)
        XCTAssertEqual(.lessThanOrEqual, compare.relOp)
        XCTAssertEqual(.time, compare.propTag1.type)
        XCTAssertEqual(0x0E06, compare.propTag1.id)
        XCTAssertEqual(.time, compare.propTag2.type)
        XCTAssertEqual(0x0039, compare.propTag2.id)

        let bitMask = try XCTUnwrap(try restriction([0x06, 0x01] + Self.tag(0x0003, 0x0E07) + Self.le32(0x00000001), standard: false).packet.payload as? Restriction.BitMaskRestriction)
        XCTAssertEqual(.nez, bitMask.bitmapRelOp)
        XCTAssertEqual(.integer32, bitMask.propTag.type)
        XCTAssertEqual(0x0E07, bitMask.propTag.id)
        XCTAssertEqual(1, bitMask.mask)

        var notInt32 = DataStream([0x06, 0x00] + Self.tag(0x0002, 0x0E07) + Self.le32(1))
        XCTAssertThrowsError(try Restriction(dataStream: &notInt32, standard: true))

        let size = try XCTUnwrap(try restriction([0x07, 0x02] + Self.tag(0x0102, 0x1000) + Self.le32(1024), standard: true).packet.payload as? Restriction.SizeRestriction)
        XCTAssertEqual(.greaterThan, size.relOp)
        XCTAssertEqual(.binary, size.propTag.type)
        XCTAssertEqual(0x1000, size.propTag.id)
        XCTAssertEqual(1024, size.size)

        let exist = try XCTUnwrap(try restriction([0x08] + Self.tag(0x0003, 0x0036), standard: false).packet.payload as? Restriction.ExistRestriction)
        XCTAssertEqual(.integer32, exist.propTag.type)
        XCTAssertEqual(0x0036, exist.propTag.id)

        var badType = DataStream([0x0C])
        XCTAssertThrowsError(try Restriction(dataStream: &badType, standard: true))
    }

    /// The Subobject field is PidTagMessageRecipients or PidTagMessageAttachments ([MS-OXCDATA] 2.12.10.1).
    func testSubObjectRestriction() throws {
        let sub: [UInt8] = [0x08] + Self.tag(0x0003, 0x0C15)
        for (id, standard) in [(UInt16(0x0E12), true), (UInt16(0x0E13), false)] {
            let result = try restriction([0x09] + Self.tag(0x000D, id) + sub, standard: standard)
            XCTAssertEqual(.subObject, result.restrictType)
            let packet = try XCTUnwrap(result.packet.payload as? Restriction.SubObjectRestriction)
            XCTAssertEqual(.objectOrEmbeddedTable, packet.subobject.type)
            XCTAssertEqual(id, packet.subobject.id)
            XCTAssertEqual(.exist, packet.restriction.restrictType)
        }

        var otherProperty = DataStream([0x09] + Self.tag(0x000D, 0x0E14) + sub)
        XCTAssertThrowsError(try Restriction(dataStream: &otherProperty, standard: true))
        var notObject = DataStream([0x09] + Self.tag(0x0003, 0x0E12) + sub)
        XCTAssertThrowsError(try Restriction(dataStream: &notObject, standard: true))
    }

    func testCommentRestriction() throws {
        for standard in [true, false] {
            let bytes: [UInt8] = EntryIDFixtures.concat(
                [0x0A, 0x02], Self.tag(0x001F, 0x3001), Self.unicode("note"), Self.tag(0x0102, 0x0FFF),
                Self.count(1, standard: standard), [0x7F], [0x01, 0x08], Self.tag(0x0003, 0x0E07)
            )
            let comment = try XCTUnwrap(try restriction(bytes, standard: standard).packet.payload as? Restriction.CommentRestriction)
            XCTAssertEqual(2, comment.taggedValuesCount)
            XCTAssertEqual("note", comment.taggedValues[0].propertyValue.propertyValue?.payload as? String)
            XCTAssertEqual(Data([0x7F]), comment.taggedValues[1].propertyValue.propertyValue?.payload as? Data)
            XCTAssertEqual(0x01, comment.restrictionPresent)
            XCTAssertEqual(.exist, comment.restriction?.restrictType)
        }

        let absent = try XCTUnwrap(try restriction([0x0A, 0x00, 0x00], standard: true).packet.payload as? Restriction.CommentRestriction)
        XCTAssertEqual(0, absent.taggedValuesCount)
        XCTAssertEqual(0x00, absent.restrictionPresent)
        XCTAssertNil(absent.restriction)

        var multivalued = DataStream(EntryIDFixtures.concat([0x0A, 0x01], Self.tag(0x1003, 0x8000), Self.le32(0), [0x00]))
        XCTAssertThrowsError(try Restriction(dataStream: &multivalued, standard: true))
    }

    func testCountRestriction() throws {
        let result = try restriction(EntryIDFixtures.concat([0x0B], Self.le32(25), [0x08], Self.tag(0x0003, 0x0E07)), standard: true)
        XCTAssertEqual(.count, result.restrictType)
        let count = try XCTUnwrap(result.packet.payload as? Restriction.CountRestriction)
        XCTAssertEqual(25, count.count)
        XCTAssertEqual(.exist, count.subRestriction.restrictType)
    }

    // MARK: - [MS-OXORULE] 2.2.5 RuleAction and ActionBlock

    private static let folderEntryID: [UInt8] = EntryIDFixtures.concat([0x00, 0x00, 0x00, 0x00], [0x1A, 0x44, 0x73, 0x90, 0xAA, 0x66, 0x11, 0xCD, 0x9B, 0xC8, 0x00, 0xAA, 0x00, 0x2F, 0xC4, 0x5A], [0x01, 0x00], [0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF, 0xFE, 0xDC, 0xBA, 0x98, 0x76, 0x54, 0x32, 0x10], [0x01, 0x02, 0x03, 0x04, 0x05, 0x06], [0x00, 0x00])

    private static let messageEntryID: [UInt8] = EntryIDFixtures.concat([0x00, 0x00, 0x00, 0x00], [0x1A, 0x44, 0x73, 0x90, 0xAA, 0x66, 0x11, 0xCD, 0x9B, 0xC8, 0x00, 0xAA, 0x00, 0x2F, 0xC4, 0x5A], [0x07, 0x00], [0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF, 0xFE, 0xDC, 0xBA, 0x98, 0x76, 0x54, 0x32, 0x10], [0x01, 0x02, 0x03, 0x04, 0x05, 0x06], [0x00, 0x00], [0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF, 0xFE, 0xDC, 0xBA, 0x98, 0x76, 0x54, 0x32, 0x10], [0x11, 0x12, 0x13, 0x14, 0x15, 0x16], [0x00, 0x00])

    func testRuleActionCountWidth() throws {
        let standard = try ruleAction(Self.le16(1) + Self.block(standard: true, type: 0x0A, data: []), standard: true)
        XCTAssertEqual(1, standard.noOfActions)
        XCTAssertEqual(9, standard.actionBlocks[0].actionLength)
        XCTAssertEqual(.delete, standard.actionBlocks[0].actionType)
        XCTAssertNil(standard.actionBlocks[0].actionData)

        let extended = try ruleAction(Self.le32(1) + Self.block(standard: false, type: 0x0B, data: []), standard: false)
        XCTAssertEqual(1, extended.noOfActions)
        XCTAssertFalse(extended.actionBlocks[0].standard)
        XCTAssertEqual(9, extended.actionBlocks[0].actionLength)
        XCTAssertEqual(.markAsRead, extended.actionBlocks[0].actionType)
        XCTAssertNil(extended.actionBlocks[0].actionData)
    }

    func testMoveCopyExtended() throws {
        let data: [UInt8] = EntryIDFixtures.concat(
            Self.le32(4), [0x01, 0x02, 0x03, 0x04], Self.le32(46), Self.folderEntryID
        )
        let action = try ruleAction(Self.le32(1) + Self.block(standard: false, type: 0x02, data: data), standard: false)
        let block = action.actionBlocks[0]
        XCTAssertEqual(UInt32(9 + data.count), block.actionLength)
        XCTAssertEqual(.copy, block.actionType)
        let copy = try XCTUnwrap(block.actionData?.payload as? ActionBlock.MoveCopyActionDataExtended)
        XCTAssertEqual(4, copy.storeEIDSize)
        XCTAssertNil(copy.storeEID)
        XCTAssertEqual(46, copy.folderEIDSize)
        let folder = try XCTUnwrap(copy.folderEID)
        XCTAssertEqual(0, folder.flags)
        XCTAssertEqual(FolderEntryID.providerUid, folder.providerUid)
        XCTAssertEqual(.privateFolder, folder.folderType)
        XCTAssertEqual(0, folder.pad)
    }

    func testMoveCopyStandardToAnotherStore() throws {
        let storeEID: [UInt8] = EntryIDFixtures.mspstUnicode
        let data: [UInt8] = EntryIDFixtures.concat(
            [0x00], Self.le16(UInt16(storeEID.count)), storeEID, Self.le16(3), [0x0A, 0x0B, 0x0C]
        )
        let action = try ruleAction(Self.le16(1) + Self.block(standard: true, type: 0x01, data: data), standard: true)
        let move = try XCTUnwrap(action.actionBlocks[0].actionData?.payload as? ActionBlock.MoveCopyActionDataStandard)
        XCTAssertEqual(0x00, move.folderInThisStore)
        XCTAssertEqual(UInt16(storeEID.count), move.storeEIDSize)
        XCTAssertNotNil(move.storeEID)
        XCTAssertEqual(3, move.folderEIDSize)
        XCTAssertEqual([0x0A, 0x0B, 0x0C], move.folderEID.payload as? [UInt8])
    }

    func testReplyActions() throws {
        let replyGuid: [UInt8] = Self.guidBytesLE
        let standardData = Self.le64(0x0000_1234_5678_0001) + Self.le64(0x0000_8765_4321_0001) + replyGuid
        let standard = try ruleAction(Self.le16(1) + Self.block(standard: true, type: 0x03, flavor: 0x00000002, data: standardData), standard: true)
        XCTAssertEqual(.reply, standard.actionBlocks[0].actionType)
        XCTAssertEqual(.st, standard.actionBlocks[0].actionFlavor)
        let reply = try XCTUnwrap(standard.actionBlocks[0].actionData?.payload as? ActionBlock.ReplyOOFReplyActionDataStandard)
        XCTAssertEqual(0x0000_1234_5678_0001, reply.replyTemplateFID.rawValue)
        XCTAssertEqual(0x0000_8765_4321_0001, reply.replyTemplateMID.rawValue)
        XCTAssertEqual(Self.commonGuid, reply.replyTemplateGUID)

        let extendedData = Self.le32(70) + Self.messageEntryID + replyGuid
        let extended = try ruleAction(Self.le32(1) + Self.block(standard: false, type: 0x04, flavor: 0x00000001, flags: 0xCAFE, data: extendedData), standard: false)
        XCTAssertEqual(.oofReply, extended.actionBlocks[0].actionType)
        XCTAssertEqual(.ns, extended.actionBlocks[0].actionFlavor)
        XCTAssertEqual(0xCAFE, extended.actionBlocks[0].actionFlags)
        let oofReply = try XCTUnwrap(extended.actionBlocks[0].actionData?.payload as? ActionBlock.ReplyOOFReplyActionDataExtended)
        XCTAssertEqual(70, oofReply.messageEIDSize)
        XCTAssertEqual(.privateMessage, oofReply.replyTemplateMessageEID.messageType)
        XCTAssertEqual(Self.commonGuid, oofReply.replyTemplateGUID)
    }

    /// ActionLength counts ActionType, ActionFlavor and ActionFlags too, so OP_DEFER_ACTION data is ActionLength - 9 bytes.
    func testDeferActionDataEndsWithTheBlock() throws {
        for standard in [true, false] {
            let clientData: [UInt8] = [0xDE, 0xAD, 0xBE, 0xEF, 0x01]
            let bytes = Self.count(2, standard: standard)
                + Self.block(standard: standard, type: 0x05, data: clientData)
                + Self.block(standard: standard, type: 0x06, data: Self.le32(0x26))
            let action = try ruleAction(bytes, standard: standard)
            XCTAssertEqual(2, action.actionBlocks.count)
            XCTAssertEqual(.deferAction, action.actionBlocks[0].actionType)
            XCTAssertEqual(14, action.actionBlocks[0].actionLength)
            XCTAssertEqual(clientData, action.actionBlocks[0].actionData?.payload as? [UInt8])
            XCTAssertEqual(.bounce, action.actionBlocks[1].actionType)
            XCTAssertEqual(.otherReasons, (action.actionBlocks[1].actionData?.payload as? ActionBlock.BounceActionData)?.bounceCode)
        }
    }

    /// The next ActionBlock starts ActionLength bytes on, even if the ActionData did not use all of them.
    func testActionBlocksFollowActionLength() throws {
        let bytes = Self.le16(2)
            + Self.block(standard: true, type: 0x06, data: Self.le32(0x0D), padding: 3)
            + Self.block(standard: true, type: 0x0A, data: [])
        let action = try ruleAction(bytes, standard: true)
        XCTAssertEqual(16, action.actionBlocks[0].actionLength)
        XCTAssertEqual(.tooLarge, (action.actionBlocks[0].actionData?.payload as? ActionBlock.BounceActionData)?.bounceCode)
        XCTAssertEqual(.delete, action.actionBlocks[1].actionType)

        // ActionData cannot run past ActionLength.
        var overrun = DataStream(EntryIDFixtures.concat(Self.le16(1), Self.le16(9 + 2), [0x06], Self.le32(0), Self.le32(0), Self.le32(0x0D)))
        XCTAssertThrowsError(try RuleAction(dataStream: &overrun, standard: true))
    }

    /// RecipientCount is 2 bytes in standard rules and 4 bytes in extended rules; NoOfProperties is 4 bytes.
    func testForwardAndDelegateActions() throws {
        for standard in [true, false] {
            let recipient: [UInt8] = EntryIDFixtures.concat(
                [0x01], Self.le32(3), Self.tag(0x0102, 0x0FFF), Self.count(3, standard: standard), [0x01, 0x02, 0x03],
                Self.tag(0x001F, 0x3001), Self.unicode("delegate1"), Self.tag(0x0003, 0x0C15), Self.le32(1)
            )
            let data = Self.count(2, standard: standard) + recipient + recipient
            let bytes = Self.count(2, standard: standard)
                + Self.block(standard: standard, type: 0x07, flavor: 0x00000003, data: data)
                + Self.block(standard: standard, type: 0x08, data: Self.count(1, standard: standard) + recipient)
            let action = try ruleAction(bytes, standard: standard)

            XCTAssertEqual(.forward, action.actionBlocks[0].actionType)
            XCTAssertEqual([.pr, .nc], action.actionBlocks[0].actionFlavor)
            let forward = try XCTUnwrap(action.actionBlocks[0].actionData?.payload as? ActionBlock.ForwardDelegateActionData)
            XCTAssertEqual(2, forward.recipientCount)
            XCTAssertEqual(2, forward.recipientBlocks.count)
            let block = forward.recipientBlocks[0]
            XCTAssertEqual(0x01, block.reserved)
            XCTAssertEqual(3, block.noOfProperties)
            XCTAssertEqual(Data([0x01, 0x02, 0x03]), block.propertyValues[0].propertyValue.propertyValue?.payload as? Data)
            XCTAssertEqual("delegate1", block.propertyValues[1].propertyValue.propertyValue?.payload as? String)
            XCTAssertEqual(1, block.propertyValues[2].propertyValue.propertyValue?.payload as? Int32)

            XCTAssertEqual(.delegate, action.actionBlocks[1].actionType)
            XCTAssertEqual(1, (action.actionBlocks[1].actionData?.payload as? ActionBlock.ForwardDelegateActionData)?.recipientCount)
        }

        var noRecipients = DataStream(Self.le16(1) + Self.block(standard: true, type: 0x07, data: Self.le16(0)))
        XCTAssertThrowsError(try RuleAction(dataStream: &noRecipients, standard: true))
    }

    func testTagAndBounceActions() throws {
        for standard in [true, false] {
            let tagged = Self.tag(0x0102, 0x1000) + Self.count(2, standard: standard) + [0x68, 0x69]
            let bytes = Self.count(2, standard: standard)
                + Self.block(standard: standard, type: 0x09, data: tagged)
                + Self.block(standard: standard, type: 0x06, data: Self.le32(0x1F))
            let action = try ruleAction(bytes, standard: standard)
            let tag = try XCTUnwrap(action.actionBlocks[0].actionData?.payload as? TaggedPropertyValue)
            XCTAssertEqual(.binary, tag.propertyTag.type)
            XCTAssertEqual(0x1000, tag.propertyTag.id)
            XCTAssertEqual(Data([0x68, 0x69]), tag.propertyValue.propertyValue?.payload as? Data)
            XCTAssertEqual(.cannotBeDisplayedToUser, (action.actionBlocks[1].actionData?.payload as? ActionBlock.BounceActionData)?.bounceCode)
        }

        var badBounce = DataStream(Self.le16(1) + Self.block(standard: true, type: 0x06, data: Self.le32(0x01)))
        XCTAssertThrowsError(try RuleAction(dataStream: &badBounce, standard: true))
        var badType = DataStream(Self.le16(1) + Self.block(standard: true, type: 0x0C, data: []))
        XCTAssertThrowsError(try RuleAction(dataStream: &badType, standard: true))
    }

    /// [MS-OXORULE] 2.2.5.1.1: PR 0x1, NC 0x2, AT 0x4, TM 0x8 for OP_FORWARD; NS 0x1, ST 0x2 for OP_REPLY.
    func testActionFlavorBits() {
        XCTAssertEqual(0x00000001, ActionBlock.Flavor.pr.rawValue)
        XCTAssertEqual(0x00000002, ActionBlock.Flavor.nc.rawValue)
        XCTAssertEqual(0x00000004, ActionBlock.Flavor.at.rawValue)
        XCTAssertEqual(0x00000008, ActionBlock.Flavor.tm.rawValue)
        XCTAssertEqual(0x00000001, ActionBlock.Flavor.ns.rawValue)
        XCTAssertEqual(0x00000002, ActionBlock.Flavor.st.rawValue)
    }

    func testServerEid() throws {
        var dataStream = DataStream(EntryIDFixtures.concat([0x01], Self.le64(0x0000_0000_0042_0001), Self.le64(0), Self.le32(0)))
        let eid = try ServerEid(dataStream: &dataStream)
        XCTAssertEqual(0x01, eid.ours)
        XCTAssertEqual(0x0000_0000_0042_0001, eid.folderId.rawValue)
        XCTAssertEqual(0, eid.messageId)
        XCTAssertEqual(0, eid.instance)
        XCTAssertEqual(0, dataStream.remainingCount)

        var messageId = DataStream(EntryIDFixtures.concat([0x01], Self.le64(1), Self.le64(1), Self.le32(0)))
        XCTAssertThrowsError(try ServerEid(dataStream: &messageId))
    }

    // MARK: - [MS-OXORULE] 2.2.4 Extended rules

    func testEmptyNamedPropertyInformationIsTwoBytes() throws {
        var dataStream = DataStream(Self.le16(0))
        let info = try NamedPropertyInformation(dataStream: &dataStream)
        XCTAssertEqual(0, info.noOfNamedProps)
        XCTAssertEqual([], info.propIds)
        XCTAssertEqual(0, info.namedPropertiesSize)
        XCTAssertEqual(0, info.namedProperties.count)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    private static let namedProperties: [UInt8] = EntryIDFixtures.concat([0x00], guidBytesLE, le32(0x8233), [0x01], guidBytesLE, [0x0A], unicode("Keys"))

    func testNamedPropertyInformation() throws {
        var dataStream = DataStream(EntryIDFixtures.concat(Self.le16(2), Self.le16(0x8001), Self.le16(0x8002), Self.le32(UInt32(Self.namedProperties.count)), Self.namedProperties))
        let info = try NamedPropertyInformation(dataStream: &dataStream)
        XCTAssertEqual(2, info.noOfNamedProps)
        XCTAssertEqual([0x8001, 0x8002], info.propIds)
        XCTAssertEqual(UInt32(Self.namedProperties.count), info.namedPropertiesSize)
        XCTAssertEqual(.identifiedByLIDField, info.namedProperties[0].kind)
        XCTAssertEqual(0x8233, info.namedProperties[0].lid)
        XCTAssertEqual(.identifiedByNameField, info.namedProperties[1].kind)
        XCTAssertEqual(10, info.namedProperties[1].nameSize)
        XCTAssertEqual("Keys", info.namedProperties[1].name)
        XCTAssertEqual(0, dataStream.remainingCount)

        // The names cannot run past NamedPropertiesSize.
        var short = DataStream(EntryIDFixtures.concat(Self.le16(2), Self.le16(0x8001), Self.le16(0x8002), Self.le32(UInt32(Self.namedProperties.count - 1)), Self.namedProperties))
        XCTAssertThrowsError(try NamedPropertyInformation(dataStream: &short))
    }

    func testExtendedRuleMessageActions() throws {
        // NamedPropertiesSize says 2 bytes more than the names use: RuleVersion starts after them.
        let info: [UInt8] = EntryIDFixtures.concat(
            Self.le16(2), Self.le16(0x8001), Self.le16(0x8002), Self.le32(UInt32(Self.namedProperties.count + 2)),
            Self.namedProperties, [0x00, 0x00]
        )
        let move: [UInt8] = EntryIDFixtures.concat(
            Self.le32(4), [0x01, 0x02, 0x03, 0x04], Self.le32(46), Self.folderEntryID
        )
        let tagged = Self.tag(0x0003, 0x8001) + Self.le32(0x00FF00FF)
        let bytes: [UInt8] = EntryIDFixtures.concat(
            info, Self.le32(1), Self.le32(2), Self.block(standard: false, type: 0x01, data: move),
            Self.block(standard: false, type: 0x09, data: tagged)
        )

        var dataStream = DataStream(bytes)
        let actions = try ExtendedRuleMessageActions(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual(2, actions.namedPropertyInformation.noOfNamedProps)
        XCTAssertEqual(1, actions.ruleVersion)
        XCTAssertEqual(2, actions.ruleActionsBuffer.noOfActions)
        XCTAssertEqual(UInt32(9 + move.count), actions.ruleActionsBuffer.actionBlocks[0].actionLength)
        XCTAssertEqual(.move, actions.ruleActionsBuffer.actionBlocks[0].actionType)
        XCTAssertEqual(.privateFolder, (actions.ruleActionsBuffer.actionBlocks[0].actionData?.payload as? ActionBlock.MoveCopyActionDataExtended)?.folderEID?.folderType)
        let tag = try XCTUnwrap(actions.ruleActionsBuffer.actionBlocks[1].actionData?.payload as? TaggedPropertyValue)
        XCTAssertEqual(0x8001, tag.propertyTag.id)
        XCTAssertEqual(0x00FF00FF, tag.propertyValue.propertyValue?.payload as? Int32)

        let storage = MockStorage(properties: [PropertyId.tagExtendedRuleMessageActions.rawValue: Data(bytes)])
        XCTAssertEqual(2, storage.extendedRuleMessageActions?.ruleActionsBuffer.actionBlocks.count)

        var badVersion = DataStream(Self.le16(0) + Self.le32(2) + Self.le32(0))
        XCTAssertThrowsError(try ExtendedRuleMessageActions(dataStream: &badVersion))
    }

    func testExtendedRuleMessageCondition() throws {
        let info: [UInt8] = EntryIDFixtures.concat(
            Self.le16(1), Self.le16(0x8001), Self.le32(21), [0x00], Self.guidBytesLE, Self.le32(0x85A3)
        )
        let content: [UInt8] = EntryIDFixtures.concat(
            [0x03], Self.le16(0x0001), Self.le16(0x0001), Self.tag(0x101F, 0x8001), Self.tag(0x001F, 0x8001),
            Self.unicode("spam")
        )
        let binary: [UInt8] = EntryIDFixtures.concat(
            [0x04, 0x04], Self.tag(0x0102, 0x0C1D), Self.tag(0x0102, 0x0C1D), Self.le32(2), [0xAB, 0xCD]
        )
        let bytes: [UInt8] = EntryIDFixtures.concat(info, [0x00], Self.le32(2), content, binary)

        var dataStream = DataStream(bytes)
        let condition = try ExtendedRuleMessageCondition(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual([0x8001], condition.namedPropertyInformation.propIds)
        XCTAssertEqual(0x85A3, condition.namedPropertyInformation.namedProperties[0].lid)
        let and = try XCTUnwrap(condition.ruleRestriction.packet.payload as? Restriction.AndRestriction)
        XCTAssertEqual(2, and.restrictCount)
        let contentPacket = try XCTUnwrap(and.restricts[0].packet.payload as? Restriction.ContentRestriction)
        XCTAssertEqual(.multipleString, contentPacket.propertyTag.type)
        XCTAssertEqual("spam", contentPacket.taggedValue.propertyValue.propertyValue?.payload as? String)
        let propertyPacket = try XCTUnwrap(and.restricts[1].packet.payload as? Restriction.PropertyRestriction)
        XCTAssertEqual(.equalTo, propertyPacket.relOp)
        XCTAssertEqual(Data([0xAB, 0xCD]), propertyPacket.taggedValue.propertyValue.propertyValue?.payload as? Data)

        let storage = MockStorage(properties: [PropertyId.tagExtendedRuleMessageCondition.rawValue: Data(bytes)])
        XCTAssertEqual(.and, storage.extendedRuleMessageCondition?.ruleRestriction.restrictType)
    }

    // MARK: - [MS-OXOSRCH] 2.2.1.2.8 PidTagSearchFolderDefinition

    /// The "Unread Mail" search folder definition of [MS-OXOSRCH] 4.1 (922 bytes).
    private static let unreadMailDefinition = hex("""
    041000004800000000000000000000000001000000003E00000001000000BCCD87182E000000C4CD8718000000000A19D6BCC8B44A4CBF5DF63A922E170C
    010014E20014EE879243A1A829B0620DBD890000020DEFA8000000000000000000000200000000000000070000000200000003000000020001001E001A00
    1E001A00100049504D2E4170706F696E746D656E74000200000003000000020001001E001A001E001A000C0049504D2E436F6E7461637400020000000300
    0000020001001E001A001E001A000D0049504D2E446973744C697374000200000003000000020001001E001A001E001A000D0049504D2E41637469766974
    79000200000003000000020001001E001A001E001A000F0049504D2E537469636B794E6F7465000200000003000000000001001E001A001E001A00090049
    504D2E5461736B000200000003000000020001001E001A001E001A000A0049504D2E5461736B2E000000000002000000000000000800000004000000050000
    000201090E0201090E2E00000000000A19D6BCC8B44A4CBF5DF63A922E170C010014E20014EE879243A1A829B0620DBD890000020DEFAE00000400000005
    0000000201090E0201090E2E00000000000A19D6BCC8B44A4CBF5DF63A922E170C01004A0BB9D92C2CA846B335575CBBF05492000001640002000004000000
    050000000201090E0201090E2E00000000000A19D6BCC8B44A4CBF5DF63A922E170C010014E20014EE879243A1A829B0620DBD890000020DD13300000400
    0000050000000201090E0201090E2E00000000000A19D6BCC8B44A4CBF5DF63A922E170C010014E20014EE879243A1A829B0620DBD890000020DEFAC0000
    04000000050000000201090E0201090E2E00000000000A19D6BCC8B44A4CBF5DF63A922E170C010014E20014EE879243A1A829B0620DBD8900000210B4D2
    000004000000050000000201090E0201090E2E00000000000A19D6BCC8B44A4CBF5DF63A922E170C010014E20014EE879243A1A829B0620DBD8900000210
    B4D3000004000000050000000201090E0201090E2E00000000000A19D6BCC8B44A4CBF5DF63A922E170C010014E20014EE879243A1A829B0620DBD890000
    0210B4D4000004000000050000000201090E0201090E2E00000000000A19D6BCC8B44A4CBF5DF63A922E170C010014E20014EE879243A1A829B0620DBD89
    00000210B4D10000010000000200000006000000000000000300070E010000000600000001000000030097100100000000000000
    """)

    func testUnreadMailSearchFolderDefinitionExample() throws {
        XCTAssertEqual(922, Self.unreadMailDefinition.count)
        var dataStream = DataStream(Self.unreadMailDefinition)
        let definition = try SearchFolderDefinition(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)

        XCTAssertEqual(0x04100000, definition.version)
        XCTAssertEqual(0x48, definition.flags.rawValue)
        XCTAssertEqual([.B, .E], definition.flags)
        XCTAssertEqual(0, definition.numericalSearch)
        XCTAssertEqual(0, definition.textSearchLength)
        XCTAssertNil(definition.textSearchExtendedLength)
        XCTAssertNil(definition.textSearch)
        XCTAssertEqual(0, definition.skipBlock1Count)
        XCTAssertEqual([], definition.skipBlock1)
        XCTAssertEqual(1, definition.deepSearch)
        XCTAssertEqual(0, definition.folderList1Length)
        XCTAssertNil(definition.folderList1ExtendedLength)
        XCTAssertNil(definition.folderList1)
        XCTAssertEqual(0x3E, definition.folderList2Length)
        let folderList2 = try XCTUnwrap(definition.folderList2)
        XCTAssertEqual(1, folderList2.entryCount)
        XCTAssertEqual(0x1887CDBC, folderList2.pad)
        XCTAssertEqual(0x2E, folderList2.entryLengths[0].length)
        XCTAssertEqual(0x1887CDC4, folderList2.entryLengths[0].pad)
        let folder = try XCTUnwrap(folderList2.entryIDs[0] as? FolderEntryID)
        XCTAssertEqual(.privateFolder, folder.folderType)
        XCTAssertNil(definition.addresses)
        XCTAssertEqual(0, definition.skipBlock2Count)
        XCTAssertEqual([], definition.skipBlock2)
        XCTAssertNil(definition.advancedSearchLow)
        XCTAssertNil(definition.advancedSearchHigh)
        XCTAssertNil(definition.advancedSearch)
        XCTAssertEqual(0, definition.skipBlock3Count)
        XCTAssertEqual([], definition.skipBlock3)

        typealias R = SearchFolderDefinition.Restriction
        let top = try XCTUnwrap(definition.searchRestriction)
        XCTAssertEqual(.and, top.restrictionType)
        let topAnd = try XCTUnwrap(top.restrictionData as? R.AndRestriction)
        XCTAssertEqual(2, topAnd.count)

        // AND of seven NOT(RES_CONTENT on PidTagMessageClass) restrictions.
        let classes = try XCTUnwrap(topAnd.restrictions[0].restrictionData as? R.AndRestriction)
        XCTAssertEqual(7, classes.count)
        let expectedClasses = ["IPM.Appointment", "IPM.Contact", "IPM.DistList", "IPM.Activity", "IPM.StickyNote", "IPM.Task", "IPM.Task."]
        let expectedFuzzyLevels: [UInt32] = [0x00010002, 0x00010002, 0x00010002, 0x00010002, 0x00010002, 0x00010000, 0x00010002]
        for (index, restriction) in classes.restrictions.enumerated() {
            XCTAssertEqual(.not, restriction.restrictionType)
            let content = try XCTUnwrap((restriction.restrictionData as? R.NotRestriction)?.subrestriction.restrictionData as? R.ContentRestriction)
            XCTAssertEqual(expectedFuzzyLevels[index], content.ulFuzzyLevel)
            XCTAssertEqual(.string8, content.tag.type)
            XCTAssertEqual(0x001A, content.tag.id)
            XCTAssertEqual(.string8, content.value.tag.type)
            XCTAssertEqual(0x001A, content.value.tag.id)
            XCTAssertEqual(expectedClasses[index], (content.value.value.payload as? String8)?.string)
        }

        // AND(AND of eight PidTagParentEntryId != folder, OR(unread, flag 0x10970003 & 1)).
        let rest = try XCTUnwrap(topAnd.restrictions[1].restrictionData as? R.AndRestriction)
        XCTAssertEqual(2, rest.count)
        let folders = try XCTUnwrap(rest.restrictions[0].restrictionData as? R.AndRestriction)
        XCTAssertEqual(8, folders.count)
        let prefix = Self.hex("000000000A19D6BCC8B44A4CBF5DF63A922E170C0100")
        let mailbox = Self.hex("14E20014EE879243A1A829B0620DBD89")
        let suffixes: [[UInt8]] = [
            mailbox + Self.hex("0000020DEFAE"), Self.hex("4A0BB9D92C2CA846B335575CBBF05492") + Self.hex("000001640002"),
            mailbox + Self.hex("0000020DD133"), mailbox + Self.hex("0000020DEFAC"), mailbox + Self.hex("00000210B4D2"),
            mailbox + Self.hex("00000210B4D3"), mailbox + Self.hex("00000210B4D4"), mailbox + Self.hex("00000210B4D1")
        ]
        for (index, restriction) in folders.restrictions.enumerated() {
            let property = try XCTUnwrap(restriction.restrictionData as? R.PropertyRestriction)
            XCTAssertEqual(0x05, property.relOp)
            XCTAssertEqual(.binary, property.tag.type)
            XCTAssertEqual(0x0E09, property.tag.id)
            XCTAssertEqual(0x0E09, property.value.tag.id)
            XCTAssertEqual(Data(prefix + suffixes[index] + [0x00, 0x00]), property.value.value.payload as? Data)
        }
        let or = try XCTUnwrap(rest.restrictions[1].restrictionData as? R.OrRestriction)
        XCTAssertEqual(2, or.count)
        let unread = try XCTUnwrap(or.restrictions[0].restrictionData as? R.BitMaskRestriction)
        XCTAssertEqual(0, unread.bitmapRelOp)
        XCTAssertEqual(.integer32, unread.tag.type)
        XCTAssertEqual(0x0E07, unread.tag.id)
        XCTAssertEqual(1, unread.comparand)
        let flagged = try XCTUnwrap(or.restrictions[1].restrictionData as? R.BitMaskRestriction)
        XCTAssertEqual(1, flagged.bitmapRelOp)
        XCTAssertEqual(0x1097, flagged.tag.id)
        XCTAssertEqual(1, flagged.comparand)

        let storage = MockStorage(properties: [PropertyId.tagScheduleInfoDelegateEntryIdsOrTagSearchFolderDefinition.rawValue: Data(Self.unreadMailDefinition)])
        XCTAssertEqual(0x3E, storage.searchFolderDefinition?.folderList2Length)
    }

    /// Every optional field present, and skip blocks that hold data: a skip block's count is a number of bytes.
    func testSearchFolderDefinitionWithEveryField() throws {
        typealias R = SearchFolderDefinition.Restriction
        let flags: UInt32 = 0x02 | 0x20 | 0x10 | 0x08 | 0x04 | 0x01 | 0x4000
        let folderList1 = String(repeating: "F", count: 300)

        func searchValue(_ type: UInt16, _ id: UInt16, _ value: [UInt8]) -> [UInt8] {
            return Self.tag(type, id) + value
        }

        let unicodeName = Self.unicode("Bob")
        let ansiAddress = Self.ascii("bob@example.com")
        let values: [[UInt8]] = [
            searchValue(0x0003, 0x0FFE, Self.le32(6)),
            searchValue(0x000A, 0x3900, Self.le32(0x8004010F)),
            searchValue(0x000B, 0x0C15, Self.le16(1)),
            searchValue(0x001F, 0x3001, Self.le16(UInt16(unicodeName.count)) + unicodeName),
            searchValue(0x001E, 0x3003, Self.le16(UInt16(ansiAddress.count)) + ansiAddress),
            searchValue(0x0040, 0x0039, Self.le32(0x11111111) + Self.le32(0x01D00000)),
            searchValue(0x0102, 0x0FFF, Self.le16(3) + [0x01, 0x02, 0x03]),
            searchValue(0x101E, 0x8000, Self.le16(2) + Self.ascii("x") + Self.ascii("yz")),
            searchValue(0x1102, 0x8001, Self.le16(2) + Self.le16(1) + [0xAA] + Self.le16(2) + [0xBB, 0xCC])
        ]
        let address = Self.le32(UInt32(values.count)) + Self.le32(0xDEADBEEF) + values.flatMap { $0 }

        let exist = Self.le32(0x08) + Self.tag(0x0003, 0x0E07)
        let comment: [UInt8] = EntryIDFixtures.concat(
            Self.le32(0x0A), Self.le32(1), exist, searchValue(0x0003, 0x6000, Self.le32(42))
        )
        let count: [UInt8] = EntryIDFixtures.concat(
            Self.le32(0x0B), Self.le32(0x05), Self.le32(0x04), Self.tag(0x0003, 0x1000), Self.tag(0x0003, 0x1001)
        )
        let property: [UInt8] = EntryIDFixtures.concat(
            Self.le32(0x04), Self.le32(0x02), Self.tag(0x0003, 0x0E08), searchValue(0x0003, 0x0E08, Self.le32(7))
        )
        let restriction: [UInt8] = EntryIDFixtures.concat(
            Self.le32(0x00), Self.le32(3), comment, count, Self.le32(0x01), Self.le32(1), Self.le32(0x02), property
        )

        let bytes: [UInt8] = EntryIDFixtures.concat(
            Self.hex("04100000"), Self.le32(flags), Self.le32(0x0001002A), [0x03],
            Array(Self.unicode("abc").dropLast(2)), Self.le32(3), [0xAA, 0xBB, 0xCC], Self.le32(0), [0xFF],
            Self.le16(300), Array(Self.unicode(folderList1).dropLast(2)), Self.le32(0), Self.le32(1), address,
            Self.le32(0), restriction, Self.le32(3), Self.le32(0), [0x01, 0x02, 0x03], Self.le32(2), [0x09, 0x08]
        )

        var dataStream = DataStream(bytes)
        let definition = try SearchFolderDefinition(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)

        XCTAssertEqual([.G, .C, .D, .E, .F, .H, .J], definition.flags)
        XCTAssertEqual(0x0001002A, definition.numericalSearch)
        XCTAssertEqual(3, definition.textSearchLength)
        XCTAssertNil(definition.textSearchExtendedLength)
        XCTAssertEqual("abc", definition.textSearch)
        XCTAssertEqual(3, definition.skipBlock1Count)
        XCTAssertEqual([0xAA, 0xBB, 0xCC], definition.skipBlock1)
        XCTAssertEqual(0, definition.deepSearch)
        XCTAssertEqual(0xFF, definition.folderList1Length)
        XCTAssertEqual(300, definition.folderList1ExtendedLength)
        XCTAssertEqual(folderList1, definition.folderList1)
        XCTAssertEqual(0, definition.folderList2Length)
        XCTAssertNil(definition.folderList2)

        let addresses = try XCTUnwrap(definition.addresses)
        XCTAssertEqual(1, addresses.addressCount)
        let entry = addresses.addresses[0]
        XCTAssertEqual(9, entry.propertyCount)
        XCTAssertEqual(0xDEADBEEF, entry.pad)
        XCTAssertEqual(6, entry.values[0].value.payload as? Int32)
        XCTAssertEqual(0x8004010F, entry.values[1].value.payload as? UInt32)
        XCTAssertEqual(true, entry.values[2].value.payload as? Bool)
        XCTAssertEqual("Bob", entry.values[3].value.payload as? String)
        XCTAssertEqual("bob@example.com", (entry.values[4].value.payload as? String8)?.string)
        XCTAssertEqual(FILETIME(dwLowDateTime: 0x11111111, dwHighDateTime: 0x01D00000).date, entry.values[5].value.payload as? Date)
        XCTAssertEqual(Data([0x01, 0x02, 0x03]), entry.values[6].value.payload as? Data)
        XCTAssertEqual(["x", "yz"], (entry.values[7].value.payload as? [String8])?.map(\.string))
        XCTAssertEqual([Data([0xAA]), Data([0xBB, 0xCC])], entry.values[8].value.payload as? [Data])
        XCTAssertEqual([0x0FFE, 0x3900, 0x0C15, 0x3001, 0x3003, 0x0039, 0x0FFF, 0x8000, 0x8001], entry.values.map { $0.tag.id })

        XCTAssertEqual(0, definition.skipBlock2Count)
        XCTAssertEqual([], definition.skipBlock2)

        let and = try XCTUnwrap(definition.searchRestriction?.restrictionData as? R.AndRestriction)
        XCTAssertEqual(3, and.count)
        let commentPacket = try XCTUnwrap(and.restrictions[0].restrictionData as? R.CommentRestriction)
        XCTAssertEqual(1, commentPacket.annotationsCount)
        XCTAssertEqual(0x0E07, (commentPacket.subrestriction.restrictionData as? R.ExistRestriction)?.tag.id)
        XCTAssertEqual(0x6000, commentPacket.annotations[0].tag.id)
        XCTAssertEqual(42, commentPacket.annotations[0].value.payload as? Int32)
        let countPacket = try XCTUnwrap(and.restrictions[1].restrictionData as? R.CountRestriction)
        let compare = try XCTUnwrap(countPacket.subrestriction.restrictionData as? R.CompareRestriction)
        XCTAssertEqual(0x04, compare.relOp)
        XCTAssertEqual(0x1000, compare.tag1.id)
        XCTAssertEqual(0x1001, compare.tag2.id)
        let orPacket = try XCTUnwrap(and.restrictions[2].restrictionData as? R.OrRestriction)
        XCTAssertEqual(1, orPacket.count)
        let notPacket = try XCTUnwrap(orPacket.restrictions[0].restrictionData as? R.NotRestriction)
        let propertyPacket = try XCTUnwrap(notPacket.subrestriction.restrictionData as? R.PropertyRestriction)
        XCTAssertEqual(0x02, propertyPacket.relOp)
        XCTAssertEqual(0x0E08, propertyPacket.tag.id)
        XCTAssertEqual(7, propertyPacket.value.value.payload as? Int32)

        XCTAssertEqual(3, definition.advancedSearchLow)
        XCTAssertEqual(0, definition.advancedSearchHigh)
        XCTAssertEqual([0x01, 0x02, 0x03], definition.advancedSearch)
        XCTAssertEqual(2, definition.skipBlock3Count)
        XCTAssertEqual([0x09, 0x08], definition.skipBlock3)
    }

    func testSearchFolderDefinitionRejectsBadLengths() {
        let header: [UInt8] = EntryIDFixtures.concat(
            Self.hex("04100000"), Self.le32(0x10), Self.le32(0), [0x00], Self.le32(0), Self.le32(0), [0x00],
            Self.le32(0), Self.le32(0)
        )

        // An AdvancedSearch length beyond the buffer (and beyond Int.max) throws rather than trapping.
        var huge = DataStream(header + Self.le32(0xFFFFFFFF) + Self.le32(0xFFFFFFFF))
        XCTAssertThrowsError(try SearchFolderDefinition(dataStream: &huge))

        // A skip block count is a byte count: 4 bytes of data, not 4 values.
        var skip = DataStream(EntryIDFixtures.concat(Self.hex("04100000"), Self.le32(0), Self.le32(0), [0x00], Self.le32(4), [0x01, 0x02, 0x03]))
        XCTAssertThrowsError(try SearchFolderDefinition(dataStream: &skip))

        // TextSearchLength must be zero without the G flag.
        var text = DataStream(EntryIDFixtures.concat(Self.hex("04100000"), Self.le32(0), Self.le32(0), [0x01, 0x41, 0x00]))
        XCTAssertThrowsError(try SearchFolderDefinition(dataStream: &text))
    }
}
