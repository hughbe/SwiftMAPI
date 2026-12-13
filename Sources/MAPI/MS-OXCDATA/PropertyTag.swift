//
//  PropertyTag.swift
//
//
//  Created by Hugh Bellamy on 07/09/2020.
//

import DataStream

/// [MS-OXCDATA] 2.9 PropertyTag Structure
/// A property tag both identifies a property and gives the data type its value.
///
/// Two tags are equal when their IDs and their stored types are, so tags with different types that aren't known
/// (both `.unknown`) stay different.
public struct PropertyTag: Hashable, CustomStringConvertible, Sendable {
    public let type: PropertyType
    public let id: UInt16
    /// The type as stored, which `type` can't give when it's `.unknown`.
    public let rawType: UInt16

    public init(dataStream: inout DataStream) throws {
        /// PropertyType (2 bytes): An unsigned integer that identifies the data type of the property value, as specified by the table in section 2.11.1.
        let typeRaw: UInt16 = try dataStream.read(endianess: .littleEndian)
        self.rawType = typeRaw
        if let type = PropertyType(rawValue: typeRaw) {
            self.type = type
        } else {
            self.type = .unknown
        }

        /// PropertyId (2 bytes): An unsigned integer that identifies the property.
        self.id = try dataStream.read(endianess: .littleEndian)
    }
    
    public var idString: String {
        if let knownId = PropertyId(rawValue: id) {
            return "\(knownId)"
        } else if id >= 0x8000 {
            return "Named property \(id.hexString)"
        } else {
            return "Unknown property: \(id.hexString)"
        }
    }
    
    public static func == (lhs: PropertyTag, rhs: PropertyTag) -> Bool {
        return lhs.id == rhs.id && lhs.rawType == rhs.rawType
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(rawType)
    }

    public var description: String {
        return "PropertyId.\(idString) (\(type))"
    }
    
    public var dataSize: Int {
        return 4
    }
    
    public func write(to dataStream: inout OutputDataStream) {
        dataStream.write(rawType, endianess: .littleEndian)
        dataStream.write(id, endianess: .littleEndian)
    }
}
