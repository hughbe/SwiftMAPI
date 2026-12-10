//
//  MessageStorage+Deprecated.swift
//

import Foundation

/// Accessors renamed to fix misspellings.
public extension MessageStorage {
    @available(*, deprecated, renamed: "receivedRepresentingFlags")
    var rReceivedRepresentingFlags: UInt32? {
        return receivedRepresentingFlags
    }

    @available(*, deprecated, renamed: "containerHierarchy")
    var containerHierachy: Data? {
        return containerHierarchy
    }

    @available(*, deprecated, renamed: "cnsetSeen")
    var cnseetSeen: Data? {
        return cnsetSeen
    }

    @available(*, deprecated, renamed: "cnsetSeenFAI")
    var cnseetSeenFAI: Data? {
        return cnsetSeenFAI
    }

    @available(*, deprecated, renamed: "cnsetRead")
    var cnseetRead: Data? {
        return cnsetRead
    }

    @available(*, deprecated, renamed: "headingPairs")
    var headingsPairs: Data? {
        return headingPairs
    }

    @available(*, deprecated, renamed: "taskDeadOccurrence")
    var taskDeadOccurence: Bool? {
        return taskDeadOccurrence
    }

    @available(*, deprecated, renamed: "httpmailSendMessage")
    var httpmailHtmlSendMessage: String? {
        return httpmailSendMessage
    }
}
