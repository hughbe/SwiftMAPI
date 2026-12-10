//
//  PropertyId+Deprecated.swift
//

/// Earlier releases exposed these property IDs under placeholder names.
public extension PropertyId {
    @available(*, deprecated, renamed: "tagEndEmbed")
    static let tafEndEmbed = PropertyId.tagEndEmbed

    @available(*, deprecated, renamed: "PR_IPM_ARCHIVE_ENTRYID")
    static let unknown0x35FF = PropertyId.PR_IPM_ARCHIVE_ENTRYID

    @available(*, deprecated, renamed: "PR_POPIMAP_UID")
    static let unknown0x0E2F = PropertyId.PR_POPIMAP_UID

    @available(*, deprecated, renamed: "PR_FREEBUSY_NT_SECURITY_DESCRIPTOR")
    static let unknown0x0F00 = PropertyId.PR_FREEBUSY_NT_SECURITY_DESCRIPTOR

    @available(*, deprecated, renamed: "ptagRcvdRepresentingSimpleDispName")
    static let unknown0x4035 = PropertyId.ptagRcvdRepresentingSimpleDispName

    @available(*, deprecated, renamed: "ptagRecipientSipUri")
    static let unknown0x5FE5 = PropertyId.ptagRecipientSipUri

    @available(*, deprecated, renamed: "PR_ICS_CHANGE_KEY")
    static let unknown0x6655 = PropertyId.PR_ICS_CHANGE_KEY

    @available(*, deprecated, renamed: "PR_VIEW_CLSID")
    static let unknown0x6833 = PropertyId.PR_VIEW_CLSID

    @available(*, deprecated, renamed: "PR_AGING_AGE_FOLDER")
    static let unknown0x6857 = PropertyId.PR_AGING_AGE_FOLDER

    @available(*, deprecated, renamed: "PR_AGING_FILE_NAME_AFTER9")
    static let unknown0x6859 = PropertyId.PR_AGING_FILE_NAME_AFTER9

    @available(*, deprecated, renamed: "PR_AGING_DEFAULT")
    static let unknown0x685E = PropertyId.PR_AGING_DEFAULT
}
