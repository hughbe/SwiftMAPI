//
//  EntryID+Description.swift
//
//
//  Created by Hugh Bellamy on 12/12/2026.
//

// Descriptions of the EntryID structures, in exactly the text Swift's reflection gives a struct with no description of
// its own: `TypeName(label: value, …)`, with each value as `String(reflecting:)` gives it, and the type's name
// qualified with its module when printed for debugging, as it is inside another value. Reflection builds that text
// slowly, and files hold many EntryIDs. FastDescriptionTests checks each against Mirror.

import WindowsDataTypes

// What `String(reflecting:)` gives each kind of field, without its run-time checks of the value's type.

@inline(__always)
private func reflectedField<T: FixedWidthInteger>(_ value: T) -> String {
    return String(value)
}

@inline(__always)
private func reflectedField(_ value: String) -> String {
    return value.debugDescription
}

@inline(__always)
private func reflectedField(_ value: [UInt8]) -> String {
    return value.debugDescription
}

/// GUID has a description and no debug description, so that is what reflection gives.
@inline(__always)
private func reflectedField(_ value: GUID) -> String {
    return value.description
}

/// Enumerations, option sets, and fields whose type is a protocol.
@inline(__always)
private func reflectedField(_ value: Any) -> String {
    return String(reflecting: value)
}

extension GeneralEntryID: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String {
        return "GeneralEntryID(flags: \(reflectedField(flags)), providerUid: \(reflectedField(providerUid)), providerData: \(reflectedField(providerData)))"
    }

    public var debugDescription: String {
        return "MAPI." + description
    }
}

extension AddressBookEntryID: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String {
        return "AddressBookEntryID(flags: \(reflectedField(flags)), providerUid: \(reflectedField(providerUid)), version: \(reflectedField(version)), type: \(reflectedField(type)), x500DN: \(reflectedField(x500DN)))"
    }

    public var debugDescription: String {
        return "MAPI." + description
    }
}

extension OneOffEntryID: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String {
        return "OneOffEntryID(flags: \(reflectedField(flags)), providerUid: \(reflectedField(providerUid)), version: \(reflectedField(version)), entryFlags: \(reflectedField(entryFlags)), displayName: \(reflectedField(displayName)), addressType: \(reflectedField(addressType)), emailAddress: \(reflectedField(emailAddress)))"
    }

    public var debugDescription: String {
        return "MAPI." + description
    }
}

extension MessageEntryID: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String {
        return "MessageEntryID(flags: \(reflectedField(flags)), providerUid: \(reflectedField(providerUid)), messageType: \(reflectedField(messageType)), folderDatabaseGuid: \(reflectedField(folderDatabaseGuid)), folderGlobalCounter: \(reflectedField(folderGlobalCounter)), pad1: \(reflectedField(pad1)), messageDatabaseGuid: \(reflectedField(messageDatabaseGuid)), messageGlobalCounter: \(reflectedField(messageGlobalCounter)), pad2: \(reflectedField(pad2)))"
    }

    public var debugDescription: String {
        return "MAPI." + description
    }
}

extension ContactAddressEntryID: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String {
        return "ContactAddressEntryID(flags: \(reflectedField(flags)), providerUid: \(reflectedField(providerUid)), version: \(reflectedField(version)), type: \(reflectedField(type)), data: \(reflectedField(data)))"
    }

    public var debugDescription: String {
        return "MAPI." + description
    }
}

extension FolderEntryID: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String {
        return "FolderEntryID(flags: \(reflectedField(flags)), providerUid: \(reflectedField(providerUid)), folderType: \(reflectedField(folderType)), databaseGuid: \(reflectedField(databaseGuid)), globalCounter: \(reflectedField(globalCounter)), pad: \(reflectedField(pad)))"
    }

    public var debugDescription: String {
        return "MAPI." + description
    }
}

extension NNTPNewsgroupFolderEntryID: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String {
        return "NNTPNewsgroupFolderEntryID(flags: \(reflectedField(flags)), providerUid: \(reflectedField(providerUid)), folderType: \(reflectedField(folderType)), newsgroupName: \(reflectedField(newsgroupName)))"
    }

    public var debugDescription: String {
        return "MAPI." + description
    }
}

extension StoreEntryID: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String {
        return "StoreEntryID(flags: \(reflectedField(flags)), providerUid: \(reflectedField(providerUid)), version: \(reflectedField(version)), flag: \(reflectedField(flag)), dllFileName: \(reflectedField(dllFileName)), wrappedProviderData: \(reflectedField(wrappedProviderData)))"
    }

    public var debugDescription: String {
        return "MAPI." + description
    }
}

extension WrappedEntryId: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String {
        return "WrappedEntryId(flags: \(reflectedField(flags)), providerUid: \(reflectedField(providerUid)), type: \(reflectedField(type)), embeddedEntryID: \(reflectedField(embeddedEntryID)))"
    }

    public var debugDescription: String {
        return "MAPI." + description
    }
}
