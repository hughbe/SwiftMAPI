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
public struct PropertyValue {
    public let propertyValue: Any?
    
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
            self.propertyValue = try dataStream.read(endianess: .littleEndian) as Int16
        case .integer32:
            /// PtypInteger32: 4 bytes; a 32-bit signed integer.
            self.propertyValue = try dataStream.read(endianess: .littleEndian) as Int32
        case .floating32:
            self.propertyValue = try dataStream.readFloat(endianess: .littleEndian)
        case .floating64:
            self.propertyValue = try dataStream.readDouble(endianess: .littleEndian)
        case .currency:
            /// PtypCurrency: 8 bytes; a 64-bit signed, scaled integer with four decimal places.
            self.propertyValue = try dataStream.readCurrency()
        case .floatingTime:
            self.propertyValue = Date(floatingTime: try dataStream.readDouble(endianess: .littleEndian))
        case .errorCode:
            self.propertyValue = try dataStream.read(endianess: .littleEndian) as UInt32
        case .boolean:
            self.propertyValue = try dataStream.read(endianess: .littleEndian) as UInt8 != 0
        case .objectOrEmbeddedTable:
            throw MAPIError.corrupted
        case .integer64:
            /// PtypInteger64: 8 bytes; a 64-bit signed integer.
            self.propertyValue = try dataStream.read(endianess: .littleEndian) as Int64
        case .string8:
            self.propertyValue = try dataStream.readNullTerminatedString8()
        case .string:
            self.propertyValue = try dataStream.readNullTerminatedUTF16String()
        case .time:
            self.propertyValue = try FILETIME(dataStream: &dataStream).date
        case .guid:
            self.propertyValue = try GUID(dataStream: &dataStream)
        case .serverId:
            /// PtypServerId: a COUNT field followed by that many bytes, which hold a structure as specified in section
            /// 2.11.1.4 when its Ours field is 0x01 and a client-defined value of any size when Ours is 0x00.
            let count = try dataStream.readCOUNT(standard: standard)
            var serverIdData = try dataStream.readDataStream(count: Int(count))
            if count > 0, try serverIdData.peek() as UInt8 == 0x01 {
                self.propertyValue = try ServerId(dataStream: &serverIdData)
                guard serverIdData.remainingCount == 0 else {
                    throw MAPIError.corrupted
                }
            } else {
                self.propertyValue = Data(try serverIdData.readBytes(count: Int(count)))
            }
        case .restriction:
            self.propertyValue = try Restriction(dataStream: &dataStream, standard: standard)
        case .ruleAction:
            /// PtypRuleAction: "a 16-bit COUNT field followed by that many rule action structures": that is a single
            /// RuleAction structure ([MS-OXORULE] 2.2.5), whose NoOfActions field is the count.
            self.propertyValue = try RuleAction(dataStream: &dataStream, standard: standard)
        case .binary:
            let count = try dataStream.readCOUNT(standard: standard)
            self.propertyValue = Data(try dataStream.readBytes(count: Int(count)))
        case .multipleInteger16:
            self.propertyValue = try readMultipleValues { try $0.read(endianess: .littleEndian) as Int16 }
        case .multipleInteger32:
            self.propertyValue = try readMultipleValues { try $0.read(endianess: .littleEndian) as Int32 }
        case .multipleFloating32:
            self.propertyValue = try readMultipleValues { try $0.readFloat(endianess: .littleEndian) }
        case .multipleFloating64:
            self.propertyValue = try readMultipleValues { try $0.readDouble(endianess: .littleEndian) }
        case .multipleCurrency:
            self.propertyValue = try readMultipleValues { try $0.readCurrency() }
        case .multipleFloatingTime:
            self.propertyValue = try readMultipleValues { Date(floatingTime: try $0.readDouble(endianess: .littleEndian)) }
        case .multipleInteger64:
            self.propertyValue = try readMultipleValues { try $0.read(endianess: .littleEndian) as Int64 }
        case .multipleString8:
            self.propertyValue = try readMultipleValues { try $0.readNullTerminatedString8() }
        case .multipleString:
            self.propertyValue = try readMultipleValues { try $0.readNullTerminatedUTF16String() }
        case .multipleTime:
            self.propertyValue = try readMultipleValues { try FILETIME(dataStream: &$0).date }
        case .multipleGuid:
            self.propertyValue = try readMultipleValues { try GUID(dataStream: &$0) }
        case .multipleBinary:
            self.propertyValue = try readMultipleValues { (dataStream) -> Data in
                let count = try dataStream.readCOUNT(standard: standard)
                return Data(try dataStream.readBytes(count: Int(count)))
            }
        case .unknown:
            /// The size of a value of an unrecognised type is unknown, so nothing after it could be read.
            throw MAPIError.corrupted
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
