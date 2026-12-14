//
//  EntryID.swift
//  
//
//  Created by Hugh Bellamy on 08/10/2020.
//

import DataStream
import WindowsDataTypes

public protocol EntryID: Sendable {
    init(dataStream: inout DataStream, size: Int) throws
    var flags: UInt32 { get }
    var providerUid: GUID { get }
    
    var dataSize: Int { get }
    func write(to dataStream: inout OutputDataStream)
}

public func getEntryID(dataStream: inout DataStream, size: Int) throws -> EntryID {
    guard size >= 0 && size <= dataStream.remainingCount else {
        throw MAPIError.corrupted
    }

    let position = dataStream.position
    /// Every EntryID starts with Flags (4 bytes) and ProviderUID (16 bytes).
    guard size >= 20 && size <= dataStream.remainingCount else {
        throw MAPIError.corrupted
    }

    /// Flags (4 bytes): This value MUST be set to 0x00000000. Bits in this field indicate under what circumstances a short-term EntryID
    /// is valid. However, in any EntryID stored in a property value, these 4 bytes MUST be zero, indicating a long-term EntryID.
    let flags: UInt32 = try dataStream.read(endianess: .littleEndian)
    
    /// ProviderUID (16 bytes): The identifier for the provider that created the EntryID. This value is used
    /// to route EntryIDs to the correct provider. Values for this field appear in the following table.
    /// EntryID UID type                      | ProviderUID value
    /// ---------------------------------------------------------------------------------------------------------
    /// Object in private message store                                   | Is set to the MailboxGuid field value provided in the RopLogon ROP response buffer ([MS-OXCROPS] section 2.2.3.1.2).
    /// Object in public message store                                    | %x1A. 44.73.90.AA.66.11.CD.9B.C8.00.AA.00.2F.C4.5A
    /// Address book recipient (1)                                            | %xDC.A7.40.C8.C0.42.10.1A.B4.B9.08.00.2B.2F.E1.82
    /// One-off recipient (1)                                                      | %x81.2B.1F.A4.BE.A3.10.19.9D.6E.00.DD.01.0F.54.02
    /// Contact address or personal distribution list recipient | %xFE.42.AA.0A.18.C7.1A.10.E8.85.0B.65.1C.24.00.00
    let providerUid = try GUID(dataStream: &dataStream)

    /// [MS-OXCDATA] 2.2.2 and 2.2.4.3: the NNTP Newsgroup Folder EntryID and the Store Object EntryID share a ProviderUID.
    /// A Store Object EntryID continues with Version (1 byte) and Flag (1 byte), both zero, while a newsgroup folder continues
    /// with FolderType (2 bytes), which is 0x000C.
    let nextWord: UInt16? = try size >= 22 ? dataStream.peek(endianess: .littleEndian) : nil
    dataStream.position = position
    switch providerUid {
    case AddressBookEntryID.providerUid:
        return try AddressBookEntryID(dataStream: &dataStream, size: size)
    case OneOffEntryID.providerUid:
        return try OneOffEntryID(dataStream: &dataStream, size: size)
    case ContactAddressEntryID.providerUid:
        return try ContactAddressEntryID(dataStream: &dataStream, size: size)
    case WrappedEntryId.providerUid:
        return try WrappedEntryId(dataStream: &dataStream, size: size)
    case MessageEntryID.providerUid:
        if size == 46 {
            return try FolderEntryID(dataStream: &dataStream, size: size)
        } else {
            return try MessageEntryID(dataStream: &dataStream, size: size)
        }
    case StoreEntryID.providerUid:
        if nextWord == NNTPNewsgroupFolderEntryID.folderType {
            return try NNTPNewsgroupFolderEntryID(dataStream: &dataStream, size: size)
        }

        return try StoreEntryID(dataStream: &dataStream, size: size)
    default:
        /// A private mailbox object's ProviderUID is the mailbox GUID ([MS-OXCDATA] 2.2.4.1, 2.2.4.2), so it cannot be recognised
        /// by its value. Guess from the length, but an EntryID of that length from some other provider is still a valid General
        /// EntryID ([MS-OXCDATA] 2.2.3), so fall back to that rather than failing.
        if flags == 0x00000000 && (size == 46 || size == 70) {
            do {
                if size == 46 {
                    return try FolderEntryID(dataStream: &dataStream, size: size)
                } else {
                    return try MessageEntryID(dataStream: &dataStream, size: size)
                }
            } catch {
                dataStream.position = position
            }
        }

        return try GeneralEntryID(dataStream: &dataStream, size: size)
    }
}
