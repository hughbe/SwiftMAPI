//
//  NNTPNewsgroupFolderEntryID.swift
//
//
//  Created by Hugh Bellamy on 12/12/2026.
//

import DataStream
import WindowsDataTypes

/// [MS-OXCDATA] 2.2.2 NNTP Newsgroup Folder EntryID Structure
/// The NNTP Newsgroup Folder EntryID structure identifies a newsgroup folder in a public message store.
public struct NNTPNewsgroupFolderEntryID: EntryID, Sendable {
    public var flags: UInt32
    public var providerUid: GUID
    public var folderType: UInt16
    public var newsgroupName: String

    /// The same ProviderUID as a Store Object EntryID ([MS-OXCDATA] section 2.2.4.3).
    public static let providerUid = StoreEntryID.providerUid

    /// FolderType: PublicNewsgroupFolder (eitLTPublicFolderByName).
    public static let folderType: UInt16 = 0x000C

    public init(dataStream: inout DataStream, size: Int) throws {
        /// The size comes from the data, so it can't be trusted: a structure can't be bigger than what's left of the stream.
        guard size >= 0 && size <= dataStream.remainingCount else {
            throw MAPIError.corrupted
        }

        let startPosition = dataStream.position
        guard size >= 4 + 16 + 2 + 1 else {
            throw MAPIError.corrupted
        }

        /// Flags (4 bytes): This value MUST be set to 0x00000000. Bits in this field indicate under what circumstances a short-term
        /// EntryID is valid. However, in any EntryID stored in a property value, these 4 bytes MUST be zero indicating a long-term EntryID.
        self.flags = try dataStream.read(endianess: .littleEndian)
        guard self.flags == 0x00000000 else {
            throw MAPIError.corrupted
        }

        /// ProviderUID (16 bytes): The identifier for the provider that created the EntryID. The value is used to route EntryIDs to the
        /// correct provider and MUST be set to %x38.A1.BB.10.05.E5.10.1A.A1.BB.08.00.2B.2A.56.C2.
        self.providerUid = try GUID(dataStream: &dataStream)
        guard self.providerUid == NNTPNewsgroupFolderEntryID.providerUid else {
            throw MAPIError.corrupted
        }

        /// FolderType (2 bytes): Folder is a public newsgroup folder. This value MUST be set to 0x000C.
        self.folderType = try dataStream.read(endianess: .littleEndian)
        guard self.folderType == NNTPNewsgroupFolderEntryID.folderType else {
            throw MAPIError.corrupted
        }

        /// NewsgroupName (variable): The name of the newsgroup formatted as a null-terminated string of 8-bit characters.
        self.newsgroupName = try dataStream.readNullTerminatedString8()

        guard dataStream.position - startPosition == size else {
            throw MAPIError.corrupted
        }
    }

    public var dataSize: Int {
        /// Flags (4 bytes) + ProviderUID (16 bytes) + FolderType (2 bytes) + NewsgroupName (variable)
        return 4 + 16 + 2 + ANSIEncoding.byteCount(newsgroupName) + 1
    }

    public func write(to dataStream: inout OutputDataStream) {
        dataStream.write(flags, endianess: .littleEndian)
        providerUid.write(to: &dataStream)
        dataStream.write(folderType, endianess: .littleEndian)
        dataStream.writeNullTerminatedString8(newsgroupName)
    }
}
