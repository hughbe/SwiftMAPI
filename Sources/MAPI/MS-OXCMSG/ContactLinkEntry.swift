//
//  ContactLinkEntry.swift
//  
//
//  Created by Hugh Bellamy on 17/10/2020.
//

import DataStream

/// [MS-OXCMSG] 2.2.1.57.1 PidLidContactLinkEntry Property
/// Type: PtypBinary ([MS-OXCDATA] section 2.11.1)
/// The PidLidContactLinkEntry property ([MS-OXPROPS] section 2.70) contains the list of address book EntryIDs
/// linked to by this Message object.
public struct ContactLinkEntry: Sendable {
    public let addrBookEntryIdCount: UInt32
    public let fieldSize: UInt32
    public let addrBookEntryIdData: [EntryID]
    public let padding: [UInt8]
    
    public init(dataStream: inout DataStream) throws {
        /// AddrBookEntryIdCount (4 bytes): The number of address book EntryIDs included in this property.
        self.addrBookEntryIdCount = try dataStream.read(endianess: .littleEndian)
        
        /// FieldSize (4 bytes): The size of the AddrBookEntryIdCount field, minus 4.
        // The text is garbled. What Outlook writes is a FlatEntryList ([MS-OXCDATA] 2.3.3): FieldSize is
        // the number of bytes that follow it, and each EntryID has its own 4-byte size and is padded to a
        // multiple of 4 bytes.
        self.fieldSize = try dataStream.read(endianess: .littleEndian)
        guard self.fieldSize <= dataStream.remainingCount else {
            throw MAPIError.corrupted
        }
        
        let position = dataStream.position
        
        /// AddrBookEntryIdData (variable): The EntryID data. Repeated the number of times specified by the
        /// AddrBookEntryIdCount field. Address book EntryIDs are specified in [MS-OXCDATA] section 2.2.5.2.
        /// Padding (3 bytes): Between 0 and 3 bytes of padding, up to the amount required to make the FieldSize
        /// field a multiple of 4. The value of each padded byte MUST be 0x0000.
        var addrBookEntryIdData: [EntryID] = []
        var padding: [UInt8] = []
        for _ in 0..<self.addrBookEntryIdCount {
            let entry = try FlatEntry(dataStream: &dataStream)
            addrBookEntryIdData.append(entry.entryID)
            
            // The last EntryID's padding may be left out.
            let paddingCount = (4 - Int(entry.size) % 4) % 4
            if dataStream.position - position + paddingCount <= Int(self.fieldSize) {
                padding += try dataStream.readBytes(count: paddingCount)
            }
        }
        
        self.addrBookEntryIdData = addrBookEntryIdData
        self.padding = padding
        
        guard dataStream.position - position == Int(self.fieldSize) else {
            throw MAPIError.corrupted
        }
    }
}
