import DataStream
import MAPI

/// One of MAPI's public parsers, for tests and fuzzers to call on damaged data. A parser may throw, but it must not crash or hang.
public struct StructureParser: Sendable {
    /// What a parser is given besides the data. A damaged file can give it any of these: a size that's negative, zero, too small
    /// or past the end of the data, and any property type.
    public struct Arguments: Sendable {
        public var size: Int
        public var word: UInt32
        public var propertyType: PropertyType
        public var contactType: ContactAddressEntryID.ContactAddressBookType

        public init(size: Int, word: UInt32, propertyType: PropertyType, contactType: ContactAddressEntryID.ContactAddressBookType) {
            self.size = size
            self.word = word
            self.propertyType = propertyType
            self.contactType = contactType
        }

        /// Every property type MAPI knows.
        public static let propertyTypes: [PropertyType] = (0 ... UInt16.max).compactMap(PropertyType.init(rawValue:))

        /// Sizes a damaged length field could give for a stream with `remaining` bytes left: negative, zero, too small, exact, past
        /// the end, and huge.
        public static func sizes(remaining: Int) -> [Int] {
            return [remaining, remaining - 1, remaining + 1, remaining * 2, -1, -0x7FFF_FFFF, 0, 1, 2, 4, 8, 16, 22, 24, 46, 70,
                    Int(Int32.max), Int.max, Int.min]
        }
    }

    public let name: String
    public let parse: @Sendable (_ stream: inout DataStream, _ arguments: Arguments) throws -> Any

    init(_ name: String, _ parse: @escaping @Sendable (inout DataStream, Arguments) throws -> Any) {
        self.name = name
        self.parse = parse
    }

    /// A parser for every "public init(dataStream: inout DataStream...)" in Sources/MAPI, and `getEntryID`. One that takes
    /// `standard` is listed for each value of it. EveryParserFuzzTests.testTheListHasEveryParser fails if one is missing.
    public static let all: [StructureParser] = [
        StructureParser("ActionBlock standard=true") { s, _ in try ActionBlock(dataStream: &s, standard: true) },
        StructureParser("ActionBlock standard=false") { s, _ in try ActionBlock(dataStream: &s, standard: false) },
        StructureParser("ActionBlock.BounceActionData") { s, _ in try ActionBlock.BounceActionData(dataStream: &s) },
        StructureParser("ActionBlock.ForwardDelegateActionData standard=true") { s, _ in try ActionBlock.ForwardDelegateActionData(dataStream: &s, standard: true) },
        StructureParser("ActionBlock.ForwardDelegateActionData standard=false") { s, _ in try ActionBlock.ForwardDelegateActionData(dataStream: &s, standard: false) },
        StructureParser("ActionBlock.ForwardDelegateActionData.RecipientBlockData standard=true") { s, _ in try ActionBlock.ForwardDelegateActionData.RecipientBlockData(dataStream: &s, standard: true) },
        StructureParser("ActionBlock.ForwardDelegateActionData.RecipientBlockData standard=false") { s, _ in try ActionBlock.ForwardDelegateActionData.RecipientBlockData(dataStream: &s, standard: false) },
        StructureParser("ActionBlock.MoveCopyActionDataExtended") { s, _ in try ActionBlock.MoveCopyActionDataExtended(dataStream: &s) },
        StructureParser("ActionBlock.MoveCopyActionDataStandard") { s, _ in try ActionBlock.MoveCopyActionDataStandard(dataStream: &s) },
        StructureParser("ActionBlock.ReplyOOFReplyActionDataExtended") { s, _ in try ActionBlock.ReplyOOFReplyActionDataExtended(dataStream: &s) },
        StructureParser("ActionBlock.ReplyOOFReplyActionDataStandard") { s, _ in try ActionBlock.ReplyOOFReplyActionDataStandard(dataStream: &s) },
        StructureParser("AdditionalRenEntryIdsEx") { s, a in try AdditionalRenEntryIdsEx(dataStream: &s, size: a.size) },
        StructureParser("AdditionalRenEntryIdsEx.PersistData") { s, _ in try AdditionalRenEntryIdsEx.PersistData(dataStream: &s) },
        StructureParser("AdditionalRenEntryIdsEx.PersistElement") { s, _ in try AdditionalRenEntryIdsEx.PersistElement(dataStream: &s) },
        StructureParser("AddressBookEntryID") { s, a in try AddressBookEntryID(dataStream: &s, size: a.size) },
        StructureParser("AppointmentRecurrencePattern") { s, _ in try AppointmentRecurrencePattern(dataStream: &s) },
        StructureParser("AppointmentTimeZoneDefinition") { s, _ in try AppointmentTimeZoneDefinition(dataStream: &s) },
        StructureParser("BusinessCardDisplayDefinition") { s, _ in try BusinessCardDisplayDefinition(dataStream: &s) },
        StructureParser("CNTRL") { s, a in try CNTRL(dataStream: &s, rowSetBasePosition: a.size) },
        StructureParser("ChangeHighlightStructure") { s, _ in try ChangeHighlightStructure(dataStream: &s) },
        StructureParser("ContactAddressEntryID") { s, a in try ContactAddressEntryID(dataStream: &s, size: a.size) },
        StructureParser("ContactAddressEntryID.ContactAddressBookData") { s, a in try ContactAddressEntryID.ContactAddressBookData(dataStream: &s, type: a.contactType, size: a.size) },
        StructureParser("ContactAddressEntryID.ContactAddressBookDirectoryData") { s, a in try ContactAddressEntryID.ContactAddressBookDirectoryData(dataStream: &s, size: a.size) },
        StructureParser("ContactAddressEntryID.ContactAddressBookDistributionListUserData") { s, a in try ContactAddressEntryID.ContactAddressBookDistributionListUserData(dataStream: &s, size: a.size, type: a.contactType) },
        StructureParser("ContactLinkEntry") { s, _ in try ContactLinkEntry(dataStream: &s) },
        StructureParser("ConversationIndex") { s, a in try ConversationIndex(dataStream: &s, size: a.size) },
        StructureParser("ConversationIndex.Header") { s, _ in try ConversationIndex.Header(dataStream: &s) },
        StructureParser("ConversationIndex.ResponseLevel") { s, _ in try ConversationIndex.ResponseLevel(dataStream: &s) },
        StructureParser("DistListMemberInfo") { s, _ in try DistListMemberInfo(dataStream: &s) },
        StructureParser("DistributionListStream") { s, _ in try DistributionListStream(dataStream: &s) },
        StructureParser("EMSMDBEntryIdData") { s, a in try EMSMDBEntryIdData(dataStream: &s, size: a.size) },
        StructureParser("EMSMDBEntryIdData.EntryIDV2") { s, _ in try EMSMDBEntryIdData.EntryIDV2(dataStream: &s) },
        StructureParser("EMSMDBEntryIdData.EntryIDV3") { s, _ in try EMSMDBEntryIdData.EntryIDV3(dataStream: &s) },
        StructureParser("ENTRYID") { s, _ in try ENTRYID(dataStream: &s) },
        StructureParser("ENTRYID") { s, a in try ENTRYID(dataStream: &s, size: a.size) },
        StructureParser("EntryList") { s, _ in try EntryList(dataStream: &s) },
        StructureParser("ExceptionInfo") { s, _ in try ExceptionInfo(dataStream: &s) },
        StructureParser("ExtendedException") { s, a in try ExtendedException(dataStream: &s, writerVersion: a.word, overrideFlags: ExceptionInfo.OverrideFlags(rawValue: UInt16(truncatingIfNeeded: a.word))) },
        StructureParser("ExtendedFolderFlags") { s, _ in try ExtendedFolderFlags(dataStream: &s) },
        StructureParser("ExtendedFolderFlags.SubProperty") { s, _ in try ExtendedFolderFlags.SubProperty(dataStream: &s) },
        StructureParser("ExtendedRuleMessageActions") { s, _ in try ExtendedRuleMessageActions(dataStream: &s) },
        StructureParser("ExtendedRuleMessageCondition") { s, _ in try ExtendedRuleMessageCondition(dataStream: &s) },
        StructureParser("FieldInfo") { s, _ in try FieldInfo(dataStream: &s) },
        StructureParser("FlatEntry") { s, _ in try FlatEntry(dataStream: &s) },
        StructureParser("FlatEntryList") { s, _ in try FlatEntryList(dataStream: &s) },
        StructureParser("FlatUID") { s, _ in try FlatUID(dataStream: &s) },
        StructureParser("FlatUID_r") { s, _ in try FlatUID_r(dataStream: &s) },
        StructureParser("FolderEntryID") { s, a in try FolderEntryID(dataStream: &s, size: a.size) },
        StructureParser("FolderID") { s, _ in try FolderID(dataStream: &s) },
        StructureParser("GID") { s, _ in try GID(dataStream: &s) },
        StructureParser("GeneralEntryID") { s, a in try GeneralEntryID(dataStream: &s, size: a.size) },
        StructureParser("GlobalObjectId") { s, _ in try GlobalObjectId(dataStream: &s) },
        StructureParser("LongTermID") { s, _ in try LongTermID(dataStream: &s) },
        StructureParser("MSPSTEntryIdData") { s, a in try MSPSTEntryIdData(dataStream: &s, size: a.size) },
        StructureParser("MessageEntryID") { s, a in try MessageEntryID(dataStream: &s, size: a.size) },
        StructureParser("MessageID") { s, _ in try MessageID(dataStream: &s) },
        StructureParser("NID") { s, _ in try NID(dataStream: &s) },
        StructureParser("NNTPNewsgroupFolderEntryID") { s, a in try NNTPNewsgroupFolderEntryID(dataStream: &s, size: a.size) },
        StructureParser("NamedPropertyInformation") { s, _ in try NamedPropertyInformation(dataStream: &s) },
        StructureParser("OneOffEntryID") { s, a in try OneOffEntryID(dataStream: &s, size: a.size) },
        StructureParser("PSTPRXEntryIdData") { s, a in try PSTPRXEntryIdData(dataStream: &s, size: a.size) },
        StructureParser("PatternTypeSpecificMonth") { s, _ in try PatternTypeSpecificMonth(dataStream: &s) },
        StructureParser("PatternTypeSpecificMonthNth") { s, _ in try PatternTypeSpecificMonthNth(dataStream: &s) },
        StructureParser("PatternTypeSpecificWeek") { s, _ in try PatternTypeSpecificWeek(dataStream: &s) },
        StructureParser("PredecessorChangeList") { s, _ in try PredecessorChangeList(dataStream: &s) },
        StructureParser("PredecessorChangeList.SizedXid") { s, _ in try PredecessorChangeList.SizedXid(dataStream: &s) },
        StructureParser("PropertyName") { s, _ in try PropertyName(dataStream: &s) },
        StructureParser("PropertyName_r") { s, _ in try PropertyName_r(dataStream: &s) },
        StructureParser("PropertyTag") { s, _ in try PropertyTag(dataStream: &s) },
        StructureParser("PropertyValue standard=true") { s, a in try PropertyValue(dataStream: &s, type: a.propertyType, standard: true) },
        StructureParser("PropertyValue standard=false") { s, a in try PropertyValue(dataStream: &s, type: a.propertyType, standard: false) },
        StructureParser("PropertyValue_r") { s, _ in try PropertyValue_r(dataStream: &s) },
        StructureParser("Record") { s, _ in try Record(dataStream: &s) },
        StructureParser("RecurrencePattern") { s, _ in try RecurrencePattern(dataStream: &s) },
        StructureParser("ReportTag") { s, _ in try ReportTag(dataStream: &s) },
        StructureParser("Restriction standard=true") { s, _ in try Restriction(dataStream: &s, standard: true) },
        StructureParser("Restriction standard=false") { s, _ in try Restriction(dataStream: &s, standard: false) },
        StructureParser("Restriction.AndRestriction standard=true") { s, _ in try Restriction.AndRestriction(dataStream: &s, standard: true) },
        StructureParser("Restriction.AndRestriction standard=false") { s, _ in try Restriction.AndRestriction(dataStream: &s, standard: false) },
        StructureParser("Restriction.AndRestriction_r standard=true") { s, _ in try Restriction.AndRestriction_r(dataStream: &s, standard: true) },
        StructureParser("Restriction.AndRestriction_r standard=false") { s, _ in try Restriction.AndRestriction_r(dataStream: &s, standard: false) },
        StructureParser("Restriction.BitMaskRestriction standard=true") { s, _ in try Restriction.BitMaskRestriction(dataStream: &s, standard: true) },
        StructureParser("Restriction.BitMaskRestriction standard=false") { s, _ in try Restriction.BitMaskRestriction(dataStream: &s, standard: false) },
        StructureParser("Restriction.BitMaskRestriction_r standard=true") { s, _ in try Restriction.BitMaskRestriction_r(dataStream: &s, standard: true) },
        StructureParser("Restriction.BitMaskRestriction_r standard=false") { s, _ in try Restriction.BitMaskRestriction_r(dataStream: &s, standard: false) },
        StructureParser("Restriction.CommentRestriction standard=true") { s, _ in try Restriction.CommentRestriction(dataStream: &s, standard: true) },
        StructureParser("Restriction.CommentRestriction standard=false") { s, _ in try Restriction.CommentRestriction(dataStream: &s, standard: false) },
        StructureParser("Restriction.ComparePropertiesRestriction standard=true") { s, _ in try Restriction.ComparePropertiesRestriction(dataStream: &s, standard: true) },
        StructureParser("Restriction.ComparePropertiesRestriction standard=false") { s, _ in try Restriction.ComparePropertiesRestriction(dataStream: &s, standard: false) },
        StructureParser("Restriction.ComparePropertiesRestriction_r standard=true") { s, _ in try Restriction.ComparePropertiesRestriction_r(dataStream: &s, standard: true) },
        StructureParser("Restriction.ComparePropertiesRestriction_r standard=false") { s, _ in try Restriction.ComparePropertiesRestriction_r(dataStream: &s, standard: false) },
        StructureParser("Restriction.ContentRestriction standard=true") { s, _ in try Restriction.ContentRestriction(dataStream: &s, standard: true) },
        StructureParser("Restriction.ContentRestriction standard=false") { s, _ in try Restriction.ContentRestriction(dataStream: &s, standard: false) },
        StructureParser("Restriction.ContentRestriction_r standard=true") { s, _ in try Restriction.ContentRestriction_r(dataStream: &s, standard: true) },
        StructureParser("Restriction.ContentRestriction_r standard=false") { s, _ in try Restriction.ContentRestriction_r(dataStream: &s, standard: false) },
        StructureParser("Restriction.CountRestriction standard=true") { s, _ in try Restriction.CountRestriction(dataStream: &s, standard: true) },
        StructureParser("Restriction.CountRestriction standard=false") { s, _ in try Restriction.CountRestriction(dataStream: &s, standard: false) },
        StructureParser("Restriction.ExistRestriction standard=true") { s, _ in try Restriction.ExistRestriction(dataStream: &s, standard: true) },
        StructureParser("Restriction.ExistRestriction standard=false") { s, _ in try Restriction.ExistRestriction(dataStream: &s, standard: false) },
        StructureParser("Restriction.ExistRestriction_r standard=true") { s, _ in try Restriction.ExistRestriction_r(dataStream: &s, standard: true) },
        StructureParser("Restriction.ExistRestriction_r standard=false") { s, _ in try Restriction.ExistRestriction_r(dataStream: &s, standard: false) },
        StructureParser("Restriction.NotRestriction standard=true") { s, _ in try Restriction.NotRestriction(dataStream: &s, standard: true) },
        StructureParser("Restriction.NotRestriction standard=false") { s, _ in try Restriction.NotRestriction(dataStream: &s, standard: false) },
        StructureParser("Restriction.NotRestriction_r standard=true") { s, _ in try Restriction.NotRestriction_r(dataStream: &s, standard: true) },
        StructureParser("Restriction.NotRestriction_r standard=false") { s, _ in try Restriction.NotRestriction_r(dataStream: &s, standard: false) },
        StructureParser("Restriction.OrRestriction standard=true") { s, _ in try Restriction.OrRestriction(dataStream: &s, standard: true) },
        StructureParser("Restriction.OrRestriction standard=false") { s, _ in try Restriction.OrRestriction(dataStream: &s, standard: false) },
        StructureParser("Restriction.OrRestriction_r standard=true") { s, _ in try Restriction.OrRestriction_r(dataStream: &s, standard: true) },
        StructureParser("Restriction.OrRestriction_r standard=false") { s, _ in try Restriction.OrRestriction_r(dataStream: &s, standard: false) },
        StructureParser("Restriction.PropertyRestriction standard=true") { s, _ in try Restriction.PropertyRestriction(dataStream: &s, standard: true) },
        StructureParser("Restriction.PropertyRestriction standard=false") { s, _ in try Restriction.PropertyRestriction(dataStream: &s, standard: false) },
        StructureParser("Restriction.PropertyRestriction_r standard=true") { s, _ in try Restriction.PropertyRestriction_r(dataStream: &s, standard: true) },
        StructureParser("Restriction.PropertyRestriction_r standard=false") { s, _ in try Restriction.PropertyRestriction_r(dataStream: &s, standard: false) },
        StructureParser("Restriction.SizeRestriction standard=true") { s, _ in try Restriction.SizeRestriction(dataStream: &s, standard: true) },
        StructureParser("Restriction.SizeRestriction standard=false") { s, _ in try Restriction.SizeRestriction(dataStream: &s, standard: false) },
        StructureParser("Restriction.SizeRestriction_r standard=true") { s, _ in try Restriction.SizeRestriction_r(dataStream: &s, standard: true) },
        StructureParser("Restriction.SizeRestriction_r standard=false") { s, _ in try Restriction.SizeRestriction_r(dataStream: &s, standard: false) },
        StructureParser("Restriction.SubObjectRestriction standard=true") { s, _ in try Restriction.SubObjectRestriction(dataStream: &s, standard: true) },
        StructureParser("Restriction.SubObjectRestriction standard=false") { s, _ in try Restriction.SubObjectRestriction(dataStream: &s, standard: false) },
        StructureParser("Restriction.SubObjectRestriction_r standard=true") { s, _ in try Restriction.SubObjectRestriction_r(dataStream: &s, standard: true) },
        StructureParser("Restriction.SubObjectRestriction_r standard=false") { s, _ in try Restriction.SubObjectRestriction_r(dataStream: &s, standard: false) },
        StructureParser("RuleAction standard=true") { s, _ in try RuleAction(dataStream: &s, standard: true) },
        StructureParser("RuleAction standard=false") { s, _ in try RuleAction(dataStream: &s, standard: false) },
        StructureParser("ScheduleInfoAppointmentTombstone") { s, _ in try ScheduleInfoAppointmentTombstone(dataStream: &s) },
        StructureParser("SearchFolderDefinition") { s, _ in try SearchFolderDefinition(dataStream: &s) },
        StructureParser("SearchFolderDefinition.AddressList") { s, _ in try SearchFolderDefinition.AddressList(dataStream: &s) },
        StructureParser("SearchFolderDefinition.AddressList.AddressEntry") { s, _ in try SearchFolderDefinition.AddressList.AddressEntry(dataStream: &s) },
        StructureParser("SearchFolderDefinition.PropertyValue") { s, _ in try SearchFolderDefinition.PropertyValue(dataStream: &s) },
        StructureParser("SearchFolderDefinition.Restriction") { s, _ in try SearchFolderDefinition.Restriction(dataStream: &s) },
        StructureParser("SearchFolderDefinition.Restriction.AndRestriction") { s, _ in try SearchFolderDefinition.Restriction.AndRestriction(dataStream: &s) },
        StructureParser("SearchFolderDefinition.Restriction.BitMaskRestriction") { s, _ in try SearchFolderDefinition.Restriction.BitMaskRestriction(dataStream: &s) },
        StructureParser("SearchFolderDefinition.Restriction.CommentRestriction") { s, _ in try SearchFolderDefinition.Restriction.CommentRestriction(dataStream: &s) },
        StructureParser("SearchFolderDefinition.Restriction.CompareRestriction") { s, _ in try SearchFolderDefinition.Restriction.CompareRestriction(dataStream: &s) },
        StructureParser("SearchFolderDefinition.Restriction.ContentRestriction") { s, _ in try SearchFolderDefinition.Restriction.ContentRestriction(dataStream: &s) },
        StructureParser("SearchFolderDefinition.Restriction.CountRestriction") { s, _ in try SearchFolderDefinition.Restriction.CountRestriction(dataStream: &s) },
        StructureParser("SearchFolderDefinition.Restriction.ExistRestriction") { s, _ in try SearchFolderDefinition.Restriction.ExistRestriction(dataStream: &s) },
        StructureParser("SearchFolderDefinition.Restriction.NotRestriction") { s, _ in try SearchFolderDefinition.Restriction.NotRestriction(dataStream: &s) },
        StructureParser("SearchFolderDefinition.Restriction.OrRestriction") { s, _ in try SearchFolderDefinition.Restriction.OrRestriction(dataStream: &s) },
        StructureParser("SearchFolderDefinition.Restriction.PropertyRestriction") { s, _ in try SearchFolderDefinition.Restriction.PropertyRestriction(dataStream: &s) },
        StructureParser("SerializedReplidGuidMap") { s, _ in try SerializedReplidGuidMap(dataStream: &s) },
        StructureParser("ServerEid") { s, _ in try ServerEid(dataStream: &s) },
        StructureParser("ServerId") { s, _ in try ServerId(dataStream: &s) },
        StructureParser("StartDateEtc") { s, _ in try StartDateEtc(dataStream: &s) },
        StructureParser("StoreEntryID") { s, a in try StoreEntryID(dataStream: &s, size: a.size) },
        StructureParser("TRow") { s, a in try TRow(dataStream: &s, rowSetBasePosition: a.size) },
        StructureParser("TRowSet") { s, _ in try TRowSet(dataStream: &s) },
        StructureParser("TZRule") { s, _ in try TZRule(dataStream: &s) },
        StructureParser("TaggedPropertyValue standard=true") { s, _ in try TaggedPropertyValue(dataStream: &s, standard: true) },
        StructureParser("TaggedPropertyValue standard=false") { s, _ in try TaggedPropertyValue(dataStream: &s, standard: false) },
        StructureParser("TimeZoneStruct") { s, _ in try TimeZoneStruct(dataStream: &s) },
        StructureParser("TypedPropertyValue standard=true") { s, _ in try TypedPropertyValue(dataStream: &s, standard: true) },
        StructureParser("TypedPropertyValue standard=false") { s, _ in try TypedPropertyValue(dataStream: &s, standard: false) },
        StructureParser("VerbStream") { s, _ in try VerbStream(dataStream: &s) },
        StructureParser("VoteOption") { s, _ in try VoteOption(dataStream: &s) },
        StructureParser("VoteOptionExtra") { s, _ in try VoteOptionExtra(dataStream: &s) },
        StructureParser("WrappedEntryId") { s, a in try WrappedEntryId(dataStream: &s, size: a.size) },
        StructureParser("XID") { s, a in try XID(dataStream: &s, size: a.size) },
        StructureParser("getEntryID") { s, a in try getEntryID(dataStream: &s, size: a.size) },
    ]
}
