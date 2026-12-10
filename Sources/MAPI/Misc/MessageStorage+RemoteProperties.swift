//
//  MessageStorage+RemoteProperties.swift
//

import Foundation

/// PSETID_Remote properties on remote (header-only) items. These are documented as Outlook
/// canonical properties at https://learn.microsoft.com/office/client-developer/outlook/mapi/,
/// not in [MS-OXPROPS].
public extension MessageStorage {
    /// PidLidRemoteEntryId Canonical Property
    /// Data type: PT_BINARY
    /// The entry ID of a remote item.
    var remoteEntryId: Data? {
        return getProperty(name: .lidRemoteEntryId)
    }

    /// PidLidRemoteMessageClass Canonical Property
    /// Data type: PT_STRING8
    /// The message class of a remote item.
    var remoteMessageClass: String? {
        return getProperty(name: .lidRemoteMessageClass)
    }

    /// PidLidRemoteTransport Canonical Property
    /// Data type: PT_STRING8
    /// The account the header item is associated with, used for POP Leave on Server.
    var remoteTransport: String? {
        return getProperty(name: .lidRemoteTransport)
    }

    /// PidLidRemoteTransferTime Canonical Property
    /// Data type: PT_LONG
    /// The transfer time, in seconds, for a remote item.
    var remoteTransferTime: UInt32? {
        return getProperty(name: .lidRemoteTransferTime)
    }

    /// PidLidRemoteTransferSize Canonical Property
    /// Data type: PT_LONG
    /// The transfer size, in bytes, for a remote item.
    var remoteTransferSize: UInt32? {
        return getProperty(name: .lidRemoteTransferSize)
    }

    /// PidLidRemoteSearchKey Canonical Property
    /// Data type: PT_BINARY
    /// The search key of a remote item.
    var remoteSearchKey: Data? {
        return getProperty(name: .lidRemoteSearchKey)
    }

    /// PidLidRemoteAttachment Canonical Property
    /// Data type: PT_BOOLEAN
    /// Whether a remote item has an attachment associated with it.
    var remoteAttachment: Bool? {
        return getProperty(name: .lidRemoteAttachment)
    }
}
