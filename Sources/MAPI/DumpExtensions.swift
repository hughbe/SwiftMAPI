//
//  DumpExtensions.swift
//  
//
//  Created by Hugh Bellamy on 28/09/2020.
//

import DataStream
import Foundation
import WindowsDataTypes


/// The name of every property ID this library knows, worked out once: describing an enum case
/// goes through reflection, which is slow to repeat for every property.
private let propertyNames: [UInt16: String] = {
    var names: [UInt16: String] = [:]
    for rawValue in UInt16.min...UInt16.max {
        let pstName = PstPropertyId(rawValue: rawValue).map { String(describing: $0) }
        let name = PropertyId(rawValue: rawValue).map { String(describing: $0) }
        // [MS-PST] 2.4.7: the name-to-ID map's properties (PidTagNameidBucketCount, PidTagNameidStreamGuid,
        // PidTagNameidBucketBase, ...) only exist in the map's own property context. Their IDs, such as
        // 0x0002 and 0x1000, are ordinary properties everywhere else: PidTagAlternateRecipientAllowed and
        // PidTagBody.
        if let pstName = pstName, !(pstName.hasPrefix("tagNameid") && name != nil) {
            names[rawValue] = pstName
        } else if let name = name {
            names[rawValue] = name
        }
    }

    return names
}()

/// The types property values usually have. Comparing a value's exact type with these is much
/// cheaper than a chain of failing `as?` casts, especially casts to array types.
private let dataTypeID = ObjectIdentifier(Data.self)
private let dataArrayTypeID = ObjectIdentifier([Data].self)
private let int32TypeID = ObjectIdentifier(Int32.self)
private let uint32TypeID = ObjectIdentifier(UInt32.self)
private let stringTypeID = ObjectIdentifier(String.self)
private let knownTypeIDs: Set<ObjectIdentifier> = [
    dataTypeID, dataArrayTypeID, int32TypeID, uint32TypeID, stringTypeID,
    ObjectIdentifier(Bool.self), ObjectIdentifier(Date.self), ObjectIdentifier(Int16.self),
    ObjectIdentifier(Int64.self), ObjectIdentifier(Double.self), ObjectIdentifier(Float.self),
    ObjectIdentifier(GUID.self), ObjectIdentifier([String].self), ObjectIdentifier([Int32].self),
    ObjectIdentifier([Int16].self), ObjectIdentifier([Int64].self)
]

/// Every property as `- name: value` lines, sorted by property ID so the output is the same on
/// every run.
public func propertiesString(properties: [UInt16: Any?], namedProperties: [UInt16: NamedProperty]?) -> String {
    func keyString(key: UInt16, value: Any?) -> String {
        if key >= 0x8000, let kvp = namedProperties?[key - 0x8000] {
            return kvp.description
        }

        // Files can contain property IDs this library does not name yet. Describing them must not crash.
        return propertyNames[key] ?? key.hexString
    }
    
    func valueString(key: UInt16, value: Any?) -> String {
        guard let value = value else {
            return "nil"
        }

        // For a known type, only the matching branch below casts; other types try each cast.
        let typeID = ObjectIdentifier(type(of: value))
        let isKnownType = knownTypeIDs.contains(typeID)
        if typeID == stringTypeID {
            return "\"\(value as! String)\""
        }

        if let binary = typeID == dataTypeID ? (value as! Data) : isKnownType ? nil : value as? Data {
            var dataStream = DataStream(binary)
            if key == PropertyId.tagPredecessorChangeList.rawValue {
                if let changeList = try? PredecessorChangeList(dataStream: &dataStream) {
                    return changeList.description
                }
            } else if key == PropertyId.tagChangeKey.rawValue {
                if let changeKey = try? XID(dataStream: &dataStream, size: dataStream.count) {
                    return changeKey.description
                }
            } else if key == PropertyId.tagEntryId.rawValue ||
                    key == PropertyId.tagReceivedByEntryId.rawValue ||
                    key == PropertyId.tagSenderEntryId.rawValue ||
                    key == PropertyId.tagSentRepresentingEntryId.rawValue ||
                    key == PropertyId.tagReceivedRepresentingEntryId.rawValue ||
                    key == PropertyId.tagRecipientEntryId.rawValue ||
                    key == PropertyId.tagRemindersOnlineEntryId.rawValue ||
                    key == PropertyId.tagIpmDraftsEntryId.rawValue ||
                    key == PropertyId.tagIpmAppointmentEntryId.rawValue ||
                    key == PropertyId.tagIpmContactEntryId.rawValue ||
                    key == PropertyId.tagIpmJournalEntryId.rawValue ||
                    key == PropertyId.tagIpmTaskEntryId.rawValue ||
                    key == PropertyId.tagIpmNoteEntryId.rawValue ||
                    key == PropertyId.tagStoreEntryId.rawValue ||
                    key == PropertyId.tagWlinkStoreEntryId.rawValue {
                // Values that don't parse (including empty ones) fall through to hex.
                if let entryId = try? getEntryID(dataStream: &dataStream, size: dataStream.count) {
                    // Every EntryID structure has a description; interpolation would look for one at run time.
                    return (entryId as? CustomStringConvertible)?.description ?? "\(entryId)"
                }
            }

            if binary.count > 750 {
                return byteHexString(binary.prefix(750)) + "..."
            }
             
            return byteHexString(binary)
        } else if let multipleBinary = typeID == dataArrayTypeID ? (value as! [Data]) : isKnownType ? nil : value as? [Data] ?? (value as? [[UInt8]])?.map({ Data($0) }) {
            var s = "[\n"
            for entry in multipleBinary.enumerated() {
                s += "\t - [\(entry.offset)] \(valueString(key: key, value: entry.element))\n"
            }
            
            s += "]"
            return s
        } else if let valueAsUInt32 = typeID == int32TypeID ? UInt32(bitPattern: value as! Int32) : typeID == uint32TypeID ? (value as! UInt32) : isKnownType ? nil : (value as? Int32).map(UInt32.init(bitPattern:)) ?? value as? UInt32 {
            // PtypInteger32 values are signed ([MS-OXCDATA] 2.11.1); flags and enumerations are their bits.
            let valueAsInt32 = Int32(bitPattern: valueAsUInt32)
            if key == PropertyId.tagImportance.rawValue, let importance = MessageImportance(rawValue: valueAsInt32) {
                return importance.stringRepresentation
            } else if key == PropertyId.tagSensitivity.rawValue, let sensitivity = MessageSensitivity(rawValue: valueAsInt32) {
                return sensitivity.stringRepresentation
            } else if key == PropertyId.tagStoreSupportMask.rawValue {
                let mask = StoreSupportMask(rawValue: valueAsInt32)
                return mask.stringRepresentation
            } else if key == PropertyId.tagValidFolderMask.rawValue {
                let mask = ValidFolderMask(rawValue: valueAsInt32)
                return mask.stringRepresentation
            } else if key == PropertyId.tagMessageFlags.rawValue {
                let flags = MessageFlags(rawValue: valueAsInt32)
                return flags.stringRepresentation
            } else if key == PropertyId.tagMessageStatus.rawValue {
                let flags = MessageStatus(rawValue: valueAsInt32)
                return flags.stringRepresentation
            } else if key == PropertyId.tagDisplayType.rawValue, let displayType = DisplayType(rawValue: valueAsInt32) {
                return displayType.stringRepresentation
            } else if key == PropertyId.tagRecipientType.rawValue, let recipientType = RecipientType(rawValue: valueAsInt32) {
                return recipientType.stringRepresentation
            } else if key == PropertyId.tagRecipientFlags.rawValue {
                let recipientFlags = RecipientFlags(rawValue: valueAsInt32)
                return recipientFlags.stringRepresentation
            } else if key == PropertyId.tagObjectType.rawValue, let objectType = ObjectType(rawValue: valueAsInt32) {
                return objectType.stringRepresentation
            } else if key == PropertyId.tagResolveMethod.rawValue, let resolveMethod = ResolveMethod(rawValue: valueAsInt32) {
                return resolveMethod.stringRepresentation
            } else if key == PropertyId.tagAccessLevel.rawValue, let accessLevel = MessageAccessLevel(rawValue: valueAsInt32) {
                return accessLevel.stringRepresentation
            } else if key == PropertyId.tagAccess.rawValue {
                let access = MessageAccess(rawValue: valueAsInt32)
                return access.stringRepresentation
            } else if key == PropertyId.tagAttachMethod.rawValue, let attachMethod = AttachMethod(rawValue: valueAsInt32) {
                return attachMethod.stringRepresentation
            } else if key == PropertyId.tagAttachFlags.rawValue {
                let flags = AttachFlags(rawValue: valueAsInt32)
                return flags.stringRepresentation
            } else if key == PropertyId.tagDisplayTypeEx.rawValue {
                let flags = DisplayTypeEx(rawValue: valueAsInt32)
                return flags.stringRepresentation
            } else if key == PropertyId.tagToDoItemFlags.rawValue {
                let flags = ToDoItemFlags(rawValue: valueAsInt32)
                return flags.stringRepresentation
            }  else if key == PropertyId.tagFlagStatus.rawValue, let flagStatus = FlagStatus(rawValue: valueAsInt32) {
                return flagStatus.stringRepresentation
            }  else if key == PropertyId.tagFollowupIcon.rawValue, let followupIcon = FollowupIcon(rawValue: valueAsInt32) {
                return followupIcon.stringRepresentation
            } else if key == PropertyId.tagSubmitFlags.rawValue {
                let flags = SubmitFlags(rawValue: valueAsInt32)
                return flags.stringRepresentation
            }
            
            if let signed = value as? Int32 {
                return signed.description
            }

            // PtypErrorCode
            return "\(valueAsUInt32.hexString)"
        } else if let valueAsString = value as? String {
            return "\"\(valueAsString)\""
        }

        // Common types, formatted the way string interpolation would but without its dynamic
        // protocol lookups.
        switch value {
        case let value as Bool:
            return value ? "true" : "false"
        case let value as Date:
            return dateDescription(value)
        case let value as Int16:
            return value.description
        case let value as Int64:
            return value.description
        case let value as Double:
            return value.description
        case let value as Float:
            return value.description
        case let value as GUID:
            return value.description
        case let value as [String]:
            return value.description
        case let value as [Int32]:
            return value.description
        case let value as [Int16]:
            return value.description
        case let value as [Int64]:
            return value.description
        default:
            return "\(value)"
        }
    }
    
    var s = ""
    for (offset, key) in properties.keys.sorted().enumerated() {
        let value = properties[key] ?? nil
        if offset != 0 {
            s += "\n"
        }

        s += "- "
        s += keyString(key: key, value: value)
        s += ": "
        s += valueString(key: key, value: value)
    }

    return s
}

private let hexDigits: [UInt8] = Array("0123456789ABCDEF".utf8)

/// The same text as `Sequence.hexString` gives bytes, `[0x01, 0xFF]`, written directly rather than one element
/// at a time through a generic iterator.
internal func byteHexString(_ data: Data) -> String {
    if data.isEmpty {
        return "[]"
    }

    // "[" and "]", "0xHH" for each byte, and ", " between them.
    let length = data.count * 6
    // Written into an array, then decoded, since String(unsafeUninitializedCapacity:) needs macOS 11.
    let utf8 = data.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) in
        [UInt8](unsafeUninitializedCapacity: length) { buffer, count in
            hexDigits.withUnsafeBufferPointer { digits in
                var index = 0
                buffer[index] = UInt8(ascii: "[")
                index += 1
                for (offset, byte) in bytes.enumerated() {
                    if offset != 0 {
                        buffer[index] = UInt8(ascii: ",")
                        buffer[index + 1] = UInt8(ascii: " ")
                        index += 2
                    }
                    buffer[index] = UInt8(ascii: "0")
                    buffer[index + 1] = UInt8(ascii: "x")
                    buffer[index + 2] = digits[Int(byte >> 4)]
                    buffer[index + 3] = digits[Int(byte & 0x0F)]
                    index += 4
                }
                buffer[index] = UInt8(ascii: "]")
                count = index + 1
            }
        }
    }
    return String(decoding: utf8, as: UTF8.self)
}

/// `Date.description`, `2006-01-02 03:04:05 +0000`, worked out directly for a whole second from 1601 to 9999, the
/// dates FILETIMEs hold, and left to Foundation for any other.
internal func dateDescription(_ date: Date) -> String {
    let interval = date.timeIntervalSince1970
    // 1601-01-01 and 10000-01-01.
    guard interval >= -11_644_473_600, interval < 253_402_300_800, interval == interval.rounded(.down) else {
        return date.description
    }

    let seconds = Int64(interval)
    var days = seconds / 86_400
    var secondOfDay = seconds % 86_400
    if secondOfDay < 0 {
        secondOfDay += 86_400
        days -= 1
    }

    // Howard Hinnant's civil_from_days, for the proleptic Gregorian calendar.
    let z = days + 719_468
    let era = (z >= 0 ? z : z - 146_096) / 146_097
    let dayOfEra = z - era * 146_097
    let yearOfEra = (dayOfEra - dayOfEra / 1_460 + dayOfEra / 36_524 - dayOfEra / 146_096) / 365
    let dayOfYear = dayOfEra - (365 * yearOfEra + yearOfEra / 4 - yearOfEra / 100)
    let shiftedMonth = (5 * dayOfYear + 2) / 153
    let day = dayOfYear - (153 * shiftedMonth + 2) / 5 + 1
    let month = shiftedMonth < 10 ? shiftedMonth + 3 : shiftedMonth - 9
    let year = yearOfEra + era * 400 + (month <= 2 ? 1 : 0)

    func digits(_ value: Int64, _ count: Int, into buffer: UnsafeMutableBufferPointer<UInt8>, at index: Int) {
        var value = value
        for position in stride(from: index + count - 1, through: index, by: -1) {
            buffer[position] = UInt8(ascii: "0") + UInt8(value % 10)
            value /= 10
        }
    }

    // "yyyy-MM-dd HH:mm:ss +0000"
    let utf8 = [UInt8](unsafeUninitializedCapacity: 25) { buffer, count in
        digits(year, 4, into: buffer, at: 0)
        buffer[4] = UInt8(ascii: "-")
        digits(month, 2, into: buffer, at: 5)
        buffer[7] = UInt8(ascii: "-")
        digits(day, 2, into: buffer, at: 8)
        buffer[10] = UInt8(ascii: " ")
        digits(secondOfDay / 3_600, 2, into: buffer, at: 11)
        buffer[13] = UInt8(ascii: ":")
        digits(secondOfDay / 60 % 60, 2, into: buffer, at: 14)
        buffer[16] = UInt8(ascii: ":")
        digits(secondOfDay % 60, 2, into: buffer, at: 17)
        for (offset, character) in " +0000".utf8.enumerated() {
            buffer[19 + offset] = character
        }
        count = 25
    }
    return String(decoding: utf8, as: UTF8.self)
}
