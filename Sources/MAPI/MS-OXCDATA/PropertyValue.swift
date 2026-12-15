//
//  PropertyValue.swift
//  
//
//  Created by Hugh Bellamy on 24/10/2020.
//

import DataStream
import Foundation
import WindowsDataTypes

/// [MS-OXCDATA] 2.11.2 Property Value Structures
/// The PropertyValue structure, as specified in section 2.11.2.1, specifies the value of the property. It contains no information
/// about the property type or id.
/// The PropertyValue_r structure, as specified in [MS-NSPI], is an encoding of the PropertyValue data structure. For property
/// values with uninterpreted byte values, the permissible number of bytes in the PropertyValue_r structure exceeds that of the
/// PropertyValue data structure, as specified in [MS-NSPI]. For property values with multiple values, the permissible number
/// of values in the PropertyValue_r structure exceeds that of the PropertyValue data structure. The semantic meaning is otherwise
/// unchanged from the PropertyValue data structure.
/// [MS-OXCDATA] 2.11.2.1 PropertyValue Structure
public struct PropertyValue: Sendable {
    /// The value, as the case for its property type, or `nil` for PtypUnspecified and PtypNull.
    public let propertyValue: Value?

    
    /// `standard` selects the count widths ([MS-OXCDATA] 2.11.1, 2.11.1.1): `true` for ROP buffers (standard rules,
    /// RopRestrict and so on), where byte counts for PtypBinary values are 16 bits wide, and `false` for extended rules
    /// ([MS-OXORULE] 2.2.4), where they are 32 bits wide. Value counts for PtypMultiple values are 32 bits wide in both.
    public init(dataStream: inout DataStream, type: PropertyType, standard: Bool) throws {
        /// [MS-OXCDATA] 2.11.1: "In the context of ROP buffers ... byte counts for PtypBinary property values are 16 bits
        /// wide and value counts for all PtypMultiple property values are 32 bits wide."
        func readMultipleValues<T>(readFunc: (inout DataStream) throws -> T) throws -> [T] {
            let count: UInt32 = try dataStream.read(endianess: .littleEndian)
            var results: [T] = []
            results.reserveCapacity(min(Int(count), dataStream.remainingCount))
            for _ in 0..<count {
                let result = try readFunc(&dataStream)
                results.append(result)
            }
            
            return results
        }
        
        switch type {
        case .unspecified:
            self.propertyValue = nil
        case .null:
            self.propertyValue = nil
        case .integer16:
            /// PtypInteger16: 2 bytes; a 16-bit signed integer ([MS-OXCDATA] 2.11.1).
            self.propertyValue = .integer16(try dataStream.read(endianess: .littleEndian))
        case .integer32:
            /// PtypInteger32: 4 bytes; a 32-bit signed integer.
            self.propertyValue = .integer32(try dataStream.read(endianess: .littleEndian))
        case .floating32:
            self.propertyValue = .floating32(try dataStream.readFloat(endianess: .littleEndian))
        case .floating64:
            self.propertyValue = .floating64(try dataStream.readDouble(endianess: .littleEndian))
        case .currency:
            /// PtypCurrency: 8 bytes; a 64-bit signed, scaled integer with four decimal places.
            self.propertyValue = .currency(try dataStream.readCurrency())
        case .floatingTime:
            self.propertyValue = .floatingTime(Date(floatingTime: try dataStream.readDouble(endianess: .littleEndian)))
        case .errorCode:
            self.propertyValue = .errorCode(try dataStream.read(endianess: .littleEndian))
        case .boolean:
            self.propertyValue = .boolean(try dataStream.read(endianess: .littleEndian) as UInt8 != 0)
        case .objectOrEmbeddedTable:
            throw MAPIError.corrupted
        case .integer64:
            /// PtypInteger64: 8 bytes; a 64-bit signed integer.
            self.propertyValue = .integer64(try dataStream.read(endianess: .littleEndian))
        case .string8:
            self.propertyValue = .string8(String8(bytes: Data(try dataStream.readNullTerminatedString8Bytes()), codePage: 1252))
        case .string:
            self.propertyValue = .string(try dataStream.readNullTerminatedUTF16String())
        case .time:
            self.propertyValue = .time(try FILETIME(dataStream: &dataStream).date)
        case .guid:
            self.propertyValue = .guid(try GUID(dataStream: &dataStream))
        case .serverId:
            /// PtypServerId: a COUNT field followed by that many bytes, which hold a structure as specified in section
            /// 2.11.1.4 when its Ours field is 0x01 and a client-defined value of any size when Ours is 0x00.
            let count = try dataStream.readCOUNT(standard: standard)
            var serverIdData = try dataStream.readDataStream(count: Int(count))
            if count > 0, try serverIdData.peek() as UInt8 == 0x01 {
                self.propertyValue = .serverId(try ServerId(dataStream: &serverIdData))
                guard serverIdData.remainingCount == 0 else {
                    throw MAPIError.corrupted
                }
            } else {
                self.propertyValue = .clientServerId(Data(try serverIdData.readBytes(count: Int(count))))
            }
        case .restriction:
            self.propertyValue = .restriction(try Restriction(dataStream: &dataStream, standard: standard))
        case .ruleAction:
            /// PtypRuleAction: "a 16-bit COUNT field followed by that many rule action structures": that is a single
            /// RuleAction structure ([MS-OXORULE] 2.2.5), whose NoOfActions field is the count.
            self.propertyValue = .ruleAction(try RuleAction(dataStream: &dataStream, standard: standard))
        case .binary:
            let count = try dataStream.readCOUNT(standard: standard)
            self.propertyValue = .binary(Data(try dataStream.readBytes(count: Int(count))))
        case .multipleInteger16:
            self.propertyValue = .multipleInteger16(try readMultipleValues { try $0.read(endianess: .littleEndian) as Int16 })
        case .multipleInteger32:
            self.propertyValue = .multipleInteger32(try readMultipleValues { try $0.read(endianess: .littleEndian) as Int32 })
        case .multipleFloating32:
            self.propertyValue = .multipleFloating32(try readMultipleValues { try $0.readFloat(endianess: .littleEndian) })
        case .multipleFloating64:
            self.propertyValue = .multipleFloating64(try readMultipleValues { try $0.readDouble(endianess: .littleEndian) })
        case .multipleCurrency:
            self.propertyValue = .multipleCurrency(try readMultipleValues { try $0.readCurrency() })
        case .multipleFloatingTime:
            self.propertyValue = .multipleFloatingTime(try readMultipleValues { Date(floatingTime: try $0.readDouble(endianess: .littleEndian)) })
        case .multipleInteger64:
            self.propertyValue = .multipleInteger64(try readMultipleValues { try $0.read(endianess: .littleEndian) as Int64 })
        case .multipleString8:
            self.propertyValue = .multipleString8(try readMultipleValues {
                String8(bytes: Data(try $0.readNullTerminatedString8Bytes()), codePage: 1252)
            })
        case .multipleString:
            self.propertyValue = .multipleString(try readMultipleValues { try $0.readNullTerminatedUTF16String() })
        case .multipleTime:
            self.propertyValue = .multipleTime(try readMultipleValues { try FILETIME(dataStream: &$0).date })
        case .multipleGuid:
            self.propertyValue = .multipleGuid(try readMultipleValues { try GUID(dataStream: &$0) })
        case .multipleBinary:
            self.propertyValue = .multipleBinary(try readMultipleValues { (dataStream) -> Data in
                let count = try dataStream.readCOUNT(standard: standard)
                return Data(try dataStream.readBytes(count: Int(count)))
            })
        case .unknown:
            /// The size of a value of an unrecognised type is unknown, so nothing after it could be read.
            throw MAPIError.corrupted
        }
    }
}

extension PropertyValue {
    /// A property value, as the case for its property type ([MS-OXCDATA] 2.11.1). `indirect` because a restriction or
    /// rule action holds property values of its own.
    public indirect enum Value: Sendable {
        /// PtypInteger16: a 16-bit signed integer.
        case integer16(Int16)
        /// PtypInteger32: a 32-bit signed integer.
        case integer32(Int32)
        /// PtypFloating32: a 32-bit floating point number.
        case floating32(Float)
        /// PtypFloating64: a 64-bit floating point number.
        case floating64(Double)
        /// PtypCurrency: a 64-bit signed integer scaled by 10,000, as a `Double`.
        case currency(Double)
        /// PtypFloatingTime: an OLE Automation date, or `nil` if it is outside the range OLE Automation allows.
        case floatingTime(Date?)
        /// PtypErrorCode: a 32-bit error code.
        case errorCode(UInt32)
        /// PtypBoolean.
        case boolean(Bool)
        /// PtypInteger64: a 64-bit signed integer.
        case integer64(Int64)
        /// PtypString8: an 8-bit string. These buffers don't say their code page, so it is decoded as Windows-1252, the
        /// code page of Western-language Windows; `String8.string(codePage:)` decodes it with another.
        case string8(String8)
        /// PtypString: a UTF-16 string.
        case string(String)
        /// PtypTime: a FILETIME.
        case time(Date)
        /// PtypGuid.
        case guid(GUID)
        /// PtypServerId whose Ours field is 0x01: a ServerId structure ([MS-OXCDATA] 2.11.1.4).
        case serverId(ServerId)
        /// PtypServerId whose Ours field is 0x00, or that is empty: a client-defined value.
        case clientServerId(Data)
        /// PtypRestriction ([MS-OXCDATA] 2.12).
        case restriction(Restriction)
        /// PtypRuleAction ([MS-OXORULE] 2.2.5).
        case ruleAction(RuleAction)
        /// PtypBinary.
        case binary(Data)
        /// PtypMultipleInteger16.
        case multipleInteger16([Int16])
        /// PtypMultipleInteger32.
        case multipleInteger32([Int32])
        /// PtypMultipleFloating32.
        case multipleFloating32([Float])
        /// PtypMultipleFloating64.
        case multipleFloating64([Double])
        /// PtypMultipleCurrency.
        case multipleCurrency([Double])
        /// PtypMultipleFloatingTime: each `nil` if it is outside the range OLE Automation allows.
        case multipleFloatingTime([Date?])
        /// PtypMultipleInteger64.
        case multipleInteger64([Int64])
        /// PtypMultipleString8, decoded as `string8` is.
        case multipleString8([String8])
        /// PtypMultipleString.
        case multipleString([String])
        /// PtypMultipleTime.
        case multipleTime([Date])
        /// PtypMultipleGuid.
        case multipleGuid([GUID])
        /// PtypMultipleBinary.
        case multipleBinary([Data])

        /// The associated value, whichever case this is.
        public var payload: Sendable {
            switch self {
            case .integer16(let value): return value
            case .integer32(let value): return value
            case .floating32(let value): return value
            case .floating64(let value): return value
            case .currency(let value): return value
            case .floatingTime(let value): return value
            case .errorCode(let value): return value
            case .boolean(let value): return value
            case .integer64(let value): return value
            case .string8(let value): return value
            case .string(let value): return value
            case .time(let value): return value
            case .guid(let value): return value
            case .serverId(let value): return value
            case .clientServerId(let value): return value
            case .restriction(let value): return value
            case .ruleAction(let value): return value
            case .binary(let value): return value
            case .multipleInteger16(let value): return value
            case .multipleInteger32(let value): return value
            case .multipleFloating32(let value): return value
            case .multipleFloating64(let value): return value
            case .multipleCurrency(let value): return value
            case .multipleFloatingTime(let value): return value
            case .multipleInteger64(let value): return value
            case .multipleString8(let value): return value
            case .multipleString(let value): return value
            case .multipleTime(let value): return value
            case .multipleGuid(let value): return value
            case .multipleBinary(let value): return value
            }
        }
    }
}

fileprivate extension DataStream {
    /// PtypCurrency ([MS-OXCDATA] 2.11.1) is signed: a negative amount has the top bit set.
    mutating func readCurrency() throws -> Double {
        let value: Int64 = try read(endianess: .littleEndian)
        return Double(value) / 10000
    }

    /// A COUNT field ([MS-OXCDATA] 2.11.1.1): 16 bits wide in ROP buffers, 32 bits wide in extended rules.
    mutating func readCOUNT(standard: Bool) throws -> UInt32 {
        if standard {
            return UInt32(try read(endianess: .littleEndian) as UInt16)
        } else {
            return try read(endianess: .littleEndian)
        }
    }
}
