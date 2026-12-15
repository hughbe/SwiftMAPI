# ``MAPI``

Read the properties, bodies and structures of Outlook messages, contacts, appointments and other MAPI items.

## Overview

SwiftMAPI defines the structures, enumerations and properties of the MAPI ecosystem, checked against Microsoft's [Exchange Server Protocols](https://learn.microsoft.com/en-us/openspecs/exchange_server_protocols/ms-oxprotlp/) and [MS-PST](https://learn.microsoft.com/en-us/openspecs/office_file_formats/ms-pst/) specifications. It doesn't read files itself: a reader such as MsgReader, PstReader or TnefReader gives each message as a ``MessageStorage``, and SwiftMAPI turns its raw properties into typed values.

```swift
let subject = message.subject
let sent = message.clientSubmitTime

switch message.bestBody {
case .html(let html)?:
    print(html)
case .text(let text)?:
    print(text)
case .rtf(let rtf)?:
    print(rtf.count, "bytes of RTF")
case nil:
    print("No body")
}
```

`bestBody` picks the body most like the original message by MS-OXBBODY's Best Body Algorithm, including the HTML or plain text that Outlook often stores only inside compressed RTF. A message whose attachments can be read is a ``MessageWithAttachments``, which also finds inline images by Content-ID or URL and says how the message is signed or encrypted.

Text is decoded with CodePages, the same way on every platform. A PtypString8 value is a ``String8``, which keeps its bytes so that it can be decoded again with another code page.

The `MAPITestSupport` library generates XCTest assertions from parsed values, for tests only.

## Topics

### Reading a message

- ``MessageStorage``
- ``MessageWithAttachments``
- ``MessageSecurity``

### Message bodies

- ``MessageBody``
- ``BodyFormat``
- ``MessageNativeBody``

### Properties

- ``PropertyId``
- ``NamedProperty``
- ``PropertyValue``
- ``PropertyType``
- ``String8``

### Errors

- ``MAPIError``
- ``MAPI_E``
- ``MAPI_W``

### [MS-OXCDATA] Data Structures

- ``AddressBookEntryID``
- ``AddressBookEntryType``
- ``ContactAddressEntryID``
- ``EMSMDBEntryIdData``
- ``EntryID``
- ``EntryList``
- ``FlatEntry``
- ``FlatEntryList``
- ``FlatUID``
- ``FlatUID_r``
- ``FolderEntryID``
- ``FolderID``
- ``GID``
- ``GeneralEntryID``
- ``LongTermID``
- ``MSPSTEntryIdData``
- ``MessageEntryID``
- ``MessageID``
- ``NNTPNewsgroupFolderEntryID``
- ``OneOffEntryFlags``
- ``OneOffEntryID``
- ``PSTPRXEntryIdData``
- ``PropertyName``
- ``PropertyName_r``
- ``PropertyTag``
- ``PropertyValue_r``
- ``Restriction``
- ``RestrictionPacket``
- ``ServerId``
- ``StoreEntryID``
- ``StoreEntryIDWrappedProviderData``
- ``StoreObjectType``
- ``TaggedPropertyValue``
- ``TypedPropertyValue``

### [MS-OXCFOLD] Folder Object Protocol

- ``FolderFlags``
- ``FolderType``

### [MS-OXCFXICS] Bulk Data Transfer Protocol

- ``CN``
- ``PredecessorChangeList``
- ``ResolveMethod``
- ``XID``

### [MS-OXCMSG] Message and Attachment Object Protocol

- ``AttachFlags``
- ``AttachMethod``
- ``AttachmentPermissionType``
- ``ContactLinkEntry``
- ``MessageFlags``
- ``MessageImportance``
- ``MessagePriority``
- ``MessageSensitivity``
- ``MessageSideEffects``
- ``MessageStatus``
- ``RetentionFlags``
- ``StartDateEtc``

### [MS-OXCPERM] Exchange Access and Operation Permissions Protocol

- ``MessageRights``

### [MS-OXCPRPT] Property and Stream Object Protocol

- ``MessageAccess``
- ``MessageAccessLevel``
- ``ObjectType``

### [MS-OXCSPAM] Spam Confidence Level Protocol

- ``JunkThreshold``

### [MS-OXCSTOR] Store Object Protocol

- ``SerializedReplidGuidMap``
- ``StoreState``

### [MS-OXCTABL] Table Object Protocol

- ``RowType``

### [MS-OXMSG] Outlook Item (.msg) File Format

- ``StoreSupportMask``

### [MS-OXNSPI] Name Service Provider Interface (NSPI) Protocol

- ``DisplayType``

### [MS-OXOABK] Address Book Object Protocol

- ``AddressBookProviderArrayType``
- ``DisplayTypeEx``

### [MS-OXOABKT] Address Book User Interface Templates Protocol

- ``CNTRL``
- ``TRow``
- ``TRowSet``

### [MS-OXOCAL] Appointment and Meeting Object Protocol

- ``AppointmentAuxiliaryFlags``
- ``AppointmentColor``
- ``AppointmentRecurrencePattern``
- ``AppointmentStateFlags``
- ``AppointmentTimeZoneDefinition``
- ``BusyStatus``
- ``ChangeHighlight``
- ``ChangeHighlightStructure``
- ``ClientIntent``
- ``ConferencingType``
- ``ContainerFlags``
- ``ExceptionInfo``
- ``ExtendedException``
- ``GlobalObjectId``
- ``MeetingType``
- ``PatternTypeSpecificMonth``
- ``PatternTypeSpecificMonthNth``
- ``PatternTypeSpecificWeek``
- ``Record``
- ``RecurrencePattern``
- ``RecurrenceType``
- ``ResponseStatus``
- ``ScheduleInfoAppointmentTombstone``
- ``ServerProcessingActions``
- ``TZRule``
- ``TZRuleFlags``
- ``TimeZoneStruct``

### [MS-OXOCFG] Configuration Information Protocol

- ``ExtendedFolderFlags``
- ``RoamingDatatypes``
- ``WlinkFlags``
- ``WlinkGroupType``
- ``WlinkSection``
- ``WlinkType``

### [MS-OXOCNTC] Contact Object Protocol

- ``AddressBookProviderEmailList``
- ``BusinessCardDisplayDefinition``
- ``ContactLinkGlobalAddressListLinkState``
- ``DistListMemberInfo``
- ``DistributionListStream``
- ``FieldInfo``
- ``Gender``
- ``PostalAddressId``
- ``WrappedEntryId``

### [MS-OXODLGT] Delegate Access Configuration Protocol

- ``DelegateFlags``

### [MS-OXODOC] Document Object Protocol

- ``PendingStateForSiteMailboxDocument``

### [MS-OXOFLAG] Informational Flagging Protocol

- ``FlagStatus``
- ``FollowupIcon``
- ``ToDoItemFlags``

### [MS-OXOJRNL] Journal Object Protocol

- ``LogFlags``

### [MS-OXOMSG] Email Object Protocol

- ``AutoProcessState``
- ``ConversationIndex``
- ``MessageEditorFormat``
- ``MessageSenderStatus``
- ``MessageUnits``
- ``RecipientFlags``
- ``RecipientType``
- ``ReportTag``
- ``VerbStream``
- ``VoteOption``
- ``VoteOptionExtra``
- ``VoteOptionSendBehavior``

### [MS-OXONOTE] Note Object Protocol

- ``NoteColor``

### [MS-OXORULE] Email Rules Protocol

- ``ActionBlock``
- ``ExtendedRuleMessageActions``
- ``ExtendedRuleMessageCondition``
- ``NamedPropertyInformation``
- ``RuleAction``
- ``RuleActionType``
- ``RuleError``
- ``RuleState``
- ``ServerEid``

### [MS-OXOSFLD] Special Folders Protocol

- ``AdditionalRenEntryIds``
- ``AdditionalRenEntryIdsEx``
- ``FreeBusyEntryIds``

### [MS-OXOSMMS] SMS and MMS Object Protocol

- ``OMSServiceType``
- ``OMSSourceType``

### [MS-OXOSRCH] Search Folder List Configuration Protocol

- ``SearchFolderDefinition``
- ``SearchFolderStorageType``
- ``SearchFolderTemplateId``
- ``SearchRestrictionData``

### [MS-OXOTASK] Task-Related Objects Protocol

- ``TaskAcceptanceState``
- ``TaskHistory``
- ``TaskMode``
- ``TaskMultipleRecipients``
- ``TaskOwnership``
- ``TaskState``
- ``TaskStatus``

### [MS-OXPROPS] Master Property List

- ``CommonlyUsedPropertySet``

### [MS-OXSHARE] Sharing Message Object Protocol

- ``SharingCapabilities``
- ``SharingFlavor``
- ``SharingResponseType``

### [MS-PST] Outlook Personal Folders (.pst) File Format

- ``ENTRYID``
- ``NID``
- ``NIDType``
- ``PstPropertyId``

### [MS-XWDCAL] Vendor Extensions for iCalendar

- ``CalendarAttendeeRole``
- ``CalendarInstanceType``
- ``CalendarTimeZoneId``
- ``OldRecurrenceType``
- ``RemoteStatus``

### Other structures and flags

- ``AcknowledgementMode``
- ``DeliveryPoint``
- ``DisplayTableControlFlags``
- ``DisplayTableControlType``
- ``FolderStatus``
- ``OpenStoreFlags``
- ``ResourceFlags``
- ``ResourceMethods``
- ``ResourceType``
- ``RpcOverHttpFlags``
- ``StatusCode``
- ``SubmitFlags``
- ``ValidFolderMask``

### Support

- ``EnumCaseRepresentable``
