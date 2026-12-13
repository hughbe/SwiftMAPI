//
//  FlatEntryList.swift
//  
//
//  Created by Hugh Bellamy on 16/10/2020.
//

import DataStream

/// [MS-OXCDATA] 2.3 EntryID Lists
/// [MS-OXCDATA] 2.3.3 FlatEntryList Structure
/// A FlatEntryList structure gives the number of EntryIDs and their total size, followed by a series of FlatEntry structures.
public struct FlatEntryList: Sendable {
    public let count: UInt32
    public let size: UInt32
    public let flatEntries: [FlatEntry]
    
    public init(dataStream: inout DataStream) throws {
        /// Count (4 bytes): An unsigned integer giving the number of FlatEntry structures in the list.
        self.count = try dataStream.read(endianess: .littleEndian)

        /// Size (4 bytes): The total size of all the FlatEntry structures including any padding between FlatEntry structures. Does not
        /// include the Count and Size fields.
        self.size = try dataStream.read(endianess: .littleEndian)
        
        let position = dataStream.position
        
        /// FlatEntries (variable): A series of FlatEntry structures with the actual EntryID data. The number of
        /// structures MUST be exactly the same as the value of the Count field, and their total size MUST be
        /// exactly the same as the value of the Size field.
        guard self.size <= dataStream.remainingCount && UInt64(self.count) * 4 <= UInt64(self.size) else {
            throw MAPIError.corrupted
        }

        var flatEntries: [FlatEntry] = []
        flatEntries.reserveCapacity(min(Int(self.count), dataStream.remainingCount))
        for i in 0..<self.count {
            let flatEntry = try FlatEntry(dataStream: &dataStream)
            flatEntries.append(flatEntry)

            /// [MS-OXCDATA] 2.3.3: To compute the offset of the next FLATENTRY structure, use the size of the previous entry rounded
            /// up to the next multiple of 4 bytes. Size counts the padding between entries; padding after the last entry is
            /// consumed only when Size includes it.
            let padding = (4 - Int(flatEntry.size % 4)) % 4
            if i < self.count - 1 || dataStream.position - position + padding == Int(self.size) {
                try dataStream.skipChecked(count: padding)
            }
        }
        
        self.flatEntries = flatEntries
        
        if dataStream.position - position != self.size {
            throw MAPIError.corrupted
        }
    }
}
