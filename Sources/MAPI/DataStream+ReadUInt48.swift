//
//  DataStream+ReadUInt48.swift
//  
//
//  Created by Hugh Bellamy on 02/10/2020.
//

import DataStream

internal extension DataStream {
    /// Reads a 6-byte GLOBCNT. GLOBCNT values are stored most significant byte first: Exchange and Outlook
    /// increment the last byte, and the GLOBSET encoding in [MS-OXCFXICS] 2.2.2.6 shares their leading
    /// ("high-order") bytes.
    mutating func readUInt48() throws -> UInt64 {
        let high: UInt16 = try read(endianess: .bigEndian)
        let low: UInt32 = try read(endianess: .bigEndian)
        return UInt64(high) << 32 | UInt64(low)
    }
}

internal extension OutputDataStream {
    /// Writes a 6-byte GLOBCNT, most significant byte first.
    mutating func writeUInt48(_ value: UInt64) {
        write(UInt16(truncatingIfNeeded: value >> 32), endianess: .bigEndian)
        write(UInt32(truncatingIfNeeded: value), endianess: .bigEndian)
    }
}

internal extension UInt64 {
    /// The GLOBCNT of a FID, MID or CN read as a little-endian UInt64: bytes 2 to 7, most significant first.
    var globalCounterOfLittleEndianId: UInt64 {
        return (self >> 16).byteSwapped >> 16
    }
}
