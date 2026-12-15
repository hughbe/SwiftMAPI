//
//  EveryParserFuzzTests.swift
//
//
//  Every public parser in MAPI, called directly, on mutated spec examples and on random bytes, with the
//  arguments a damaged file can give it: sizes that are negative, zero, too small or past the end of the
//  data, and any property type. A parser may throw, but it must not crash or hang.
//
//  MutationFuzzTests reaches nested structures only through the top-level parsers that contain them;
//  this calls each one, so a structure is checked even where no spec example leads to it.
//
//  The list is every "public init(dataStream: inout DataStream...)" in Sources/MAPI.
//  testTheListHasEveryParser fails if one is added without being listed here.
//
//  The default run takes a few seconds. For a long run, set MAPI_FUZZ_ITERATIONS, for example
//  MAPI_FUZZ_ITERATIONS=2000 swift test --filter EveryParserFuzzTests.
//

import DataStream
import Foundation
@testable import MAPI
import XCTest

final class EveryParserFuzzTests: XCTestCase {
    typealias Generator = ParserHardeningTests.SeededGenerator

    static let parsers: [(String, @Sendable (inout DataStream, inout Generator) throws -> Void)] = [
        ("ActionBlock standard=true", { s, _ in _ = try ActionBlock(dataStream: &s, standard: true) }),
        ("ActionBlock standard=false", { s, _ in _ = try ActionBlock(dataStream: &s, standard: false) }),
        ("ActionBlock.BounceActionData", { s, _ in _ = try ActionBlock.BounceActionData(dataStream: &s) }),
        ("ActionBlock.ForwardDelegateActionData standard=true", { s, _ in _ = try ActionBlock.ForwardDelegateActionData(dataStream: &s, standard: true) }),
        ("ActionBlock.ForwardDelegateActionData standard=false", { s, _ in _ = try ActionBlock.ForwardDelegateActionData(dataStream: &s, standard: false) }),
        ("ActionBlock.ForwardDelegateActionData.RecipientBlockData standard=true", { s, _ in _ = try ActionBlock.ForwardDelegateActionData.RecipientBlockData(dataStream: &s, standard: true) }),
        ("ActionBlock.ForwardDelegateActionData.RecipientBlockData standard=false", { s, _ in _ = try ActionBlock.ForwardDelegateActionData.RecipientBlockData(dataStream: &s, standard: false) }),
        ("ActionBlock.MoveCopyActionDataExtended", { s, _ in _ = try ActionBlock.MoveCopyActionDataExtended(dataStream: &s) }),
        ("ActionBlock.MoveCopyActionDataStandard", { s, _ in _ = try ActionBlock.MoveCopyActionDataStandard(dataStream: &s) }),
        ("ActionBlock.ReplyOOFReplyActionDataExtended", { s, _ in _ = try ActionBlock.ReplyOOFReplyActionDataExtended(dataStream: &s) }),
        ("ActionBlock.ReplyOOFReplyActionDataStandard", { s, _ in _ = try ActionBlock.ReplyOOFReplyActionDataStandard(dataStream: &s) }),
        ("AdditionalRenEntryIdsEx", { s, g in _ = try AdditionalRenEntryIdsEx(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("AdditionalRenEntryIdsEx.PersistData", { s, _ in _ = try AdditionalRenEntryIdsEx.PersistData(dataStream: &s) }),
        ("AdditionalRenEntryIdsEx.PersistElement", { s, _ in _ = try AdditionalRenEntryIdsEx.PersistElement(dataStream: &s) }),
        ("AddressBookEntryID", { s, g in _ = try AddressBookEntryID(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("AppointmentRecurrencePattern", { s, _ in _ = try AppointmentRecurrencePattern(dataStream: &s) }),
        ("AppointmentTimeZoneDefinition", { s, _ in _ = try AppointmentTimeZoneDefinition(dataStream: &s) }),
        ("BusinessCardDisplayDefinition", { s, _ in _ = try BusinessCardDisplayDefinition(dataStream: &s) }),
        ("CNTRL", { s, g in _ = try CNTRL(dataStream: &s, rowSetBasePosition: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("ChangeHighlightStructure", { s, _ in _ = try ChangeHighlightStructure(dataStream: &s) }),
        ("ContactAddressEntryID", { s, g in _ = try ContactAddressEntryID(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("ContactAddressEntryID.ContactAddressBookData", { s, g in _ = try ContactAddressEntryID.ContactAddressBookData(dataStream: &s, type: EveryParserFuzzTests.contactType(using: &g), size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("ContactAddressEntryID.ContactAddressBookDirectoryData", { s, g in _ = try ContactAddressEntryID.ContactAddressBookDirectoryData(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("ContactAddressEntryID.ContactAddressBookDistributionListUserData", { s, g in _ = try ContactAddressEntryID.ContactAddressBookDistributionListUserData(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g), type: EveryParserFuzzTests.contactType(using: &g)) }),
        ("ContactLinkEntry", { s, _ in _ = try ContactLinkEntry(dataStream: &s) }),
        ("ConversationIndex", { s, g in _ = try ConversationIndex(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("ConversationIndex.Header", { s, _ in _ = try ConversationIndex.Header(dataStream: &s) }),
        ("ConversationIndex.ResponseLevel", { s, _ in _ = try ConversationIndex.ResponseLevel(dataStream: &s) }),
        ("DistListMemberInfo", { s, _ in _ = try DistListMemberInfo(dataStream: &s) }),
        ("DistributionListStream", { s, _ in _ = try DistributionListStream(dataStream: &s) }),
        ("EMSMDBEntryIdData", { s, g in _ = try EMSMDBEntryIdData(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("EMSMDBEntryIdData.EntryIDV2", { s, _ in _ = try EMSMDBEntryIdData.EntryIDV2(dataStream: &s) }),
        ("EMSMDBEntryIdData.EntryIDV3", { s, _ in _ = try EMSMDBEntryIdData.EntryIDV3(dataStream: &s) }),
        ("ENTRYID", { s, _ in _ = try ENTRYID(dataStream: &s) }),
        ("ENTRYID", { s, g in _ = try ENTRYID(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("EntryList", { s, _ in _ = try EntryList(dataStream: &s) }),
        ("ExceptionInfo", { s, _ in _ = try ExceptionInfo(dataStream: &s) }),
        ("ExtendedException", { s, g in _ = try ExtendedException(dataStream: &s, writerVersion: EveryParserFuzzTests.word(using: &g), overrideFlags: ExceptionInfo.OverrideFlags(rawValue: UInt16.random(in: 0...UInt16.max, using: &g))) }),
        ("ExtendedFolderFlags", { s, _ in _ = try ExtendedFolderFlags(dataStream: &s) }),
        ("ExtendedFolderFlags.SubProperty", { s, _ in _ = try ExtendedFolderFlags.SubProperty(dataStream: &s) }),
        ("ExtendedRuleMessageActions", { s, _ in _ = try ExtendedRuleMessageActions(dataStream: &s) }),
        ("ExtendedRuleMessageCondition", { s, _ in _ = try ExtendedRuleMessageCondition(dataStream: &s) }),
        ("FieldInfo", { s, _ in _ = try FieldInfo(dataStream: &s) }),
        ("FlatEntry", { s, _ in _ = try FlatEntry(dataStream: &s) }),
        ("FlatEntryList", { s, _ in _ = try FlatEntryList(dataStream: &s) }),
        ("FlatUID", { s, _ in _ = try FlatUID(dataStream: &s) }),
        ("FlatUID_r", { s, _ in _ = try FlatUID_r(dataStream: &s) }),
        ("FolderEntryID", { s, g in _ = try FolderEntryID(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("FolderID", { s, _ in _ = try FolderID(dataStream: &s) }),
        ("GID", { s, _ in _ = try GID(dataStream: &s) }),
        ("GeneralEntryID", { s, g in _ = try GeneralEntryID(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("GlobalObjectId", { s, _ in _ = try GlobalObjectId(dataStream: &s) }),
        ("LongTermID", { s, _ in _ = try LongTermID(dataStream: &s) }),
        ("MSPSTEntryIdData", { s, g in _ = try MSPSTEntryIdData(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("MessageEntryID", { s, g in _ = try MessageEntryID(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("MessageID", { s, _ in _ = try MessageID(dataStream: &s) }),
        ("NID", { s, _ in _ = try NID(dataStream: &s) }),
        ("NNTPNewsgroupFolderEntryID", { s, g in _ = try NNTPNewsgroupFolderEntryID(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("NamedPropertyInformation", { s, _ in _ = try NamedPropertyInformation(dataStream: &s) }),
        ("OneOffEntryID", { s, g in _ = try OneOffEntryID(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("PSTPRXEntryIdData", { s, g in _ = try PSTPRXEntryIdData(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("PatternTypeSpecificMonth", { s, _ in _ = try PatternTypeSpecificMonth(dataStream: &s) }),
        ("PatternTypeSpecificMonthNth", { s, _ in _ = try PatternTypeSpecificMonthNth(dataStream: &s) }),
        ("PatternTypeSpecificWeek", { s, _ in _ = try PatternTypeSpecificWeek(dataStream: &s) }),
        ("PredecessorChangeList", { s, _ in _ = try PredecessorChangeList(dataStream: &s) }),
        ("PredecessorChangeList.SizedXid", { s, _ in _ = try PredecessorChangeList.SizedXid(dataStream: &s) }),
        ("PropertyName", { s, _ in _ = try PropertyName(dataStream: &s) }),
        ("PropertyName_r", { s, _ in _ = try PropertyName_r(dataStream: &s) }),
        ("PropertyTag", { s, _ in _ = try PropertyTag(dataStream: &s) }),
        ("PropertyValue standard=true", { s, g in _ = try PropertyValue(dataStream: &s, type: EveryParserFuzzTests.propertyTypes.randomElement(using: &g)!, standard: true) }),
        ("PropertyValue standard=false", { s, g in _ = try PropertyValue(dataStream: &s, type: EveryParserFuzzTests.propertyTypes.randomElement(using: &g)!, standard: false) }),
        ("PropertyValue_r", { s, _ in _ = try PropertyValue_r(dataStream: &s) }),
        ("Record", { s, _ in _ = try Record(dataStream: &s) }),
        ("RecurrencePattern", { s, _ in _ = try RecurrencePattern(dataStream: &s) }),
        ("ReportTag", { s, _ in _ = try ReportTag(dataStream: &s) }),
        ("Restriction standard=true", { s, _ in _ = try Restriction(dataStream: &s, standard: true) }),
        ("Restriction standard=false", { s, _ in _ = try Restriction(dataStream: &s, standard: false) }),
        ("Restriction.AndRestriction standard=true", { s, _ in _ = try Restriction.AndRestriction(dataStream: &s, standard: true) }),
        ("Restriction.AndRestriction standard=false", { s, _ in _ = try Restriction.AndRestriction(dataStream: &s, standard: false) }),
        ("Restriction.AndRestriction_r standard=true", { s, _ in _ = try Restriction.AndRestriction_r(dataStream: &s, standard: true) }),
        ("Restriction.AndRestriction_r standard=false", { s, _ in _ = try Restriction.AndRestriction_r(dataStream: &s, standard: false) }),
        ("Restriction.BitMaskRestriction standard=true", { s, _ in _ = try Restriction.BitMaskRestriction(dataStream: &s, standard: true) }),
        ("Restriction.BitMaskRestriction standard=false", { s, _ in _ = try Restriction.BitMaskRestriction(dataStream: &s, standard: false) }),
        ("Restriction.BitMaskRestriction_r standard=true", { s, _ in _ = try Restriction.BitMaskRestriction_r(dataStream: &s, standard: true) }),
        ("Restriction.BitMaskRestriction_r standard=false", { s, _ in _ = try Restriction.BitMaskRestriction_r(dataStream: &s, standard: false) }),
        ("Restriction.CommentRestriction standard=true", { s, _ in _ = try Restriction.CommentRestriction(dataStream: &s, standard: true) }),
        ("Restriction.CommentRestriction standard=false", { s, _ in _ = try Restriction.CommentRestriction(dataStream: &s, standard: false) }),
        ("Restriction.ComparePropertiesRestriction standard=true", { s, _ in _ = try Restriction.ComparePropertiesRestriction(dataStream: &s, standard: true) }),
        ("Restriction.ComparePropertiesRestriction standard=false", { s, _ in _ = try Restriction.ComparePropertiesRestriction(dataStream: &s, standard: false) }),
        ("Restriction.ComparePropertiesRestriction_r standard=true", { s, _ in _ = try Restriction.ComparePropertiesRestriction_r(dataStream: &s, standard: true) }),
        ("Restriction.ComparePropertiesRestriction_r standard=false", { s, _ in _ = try Restriction.ComparePropertiesRestriction_r(dataStream: &s, standard: false) }),
        ("Restriction.ContentRestriction standard=true", { s, _ in _ = try Restriction.ContentRestriction(dataStream: &s, standard: true) }),
        ("Restriction.ContentRestriction standard=false", { s, _ in _ = try Restriction.ContentRestriction(dataStream: &s, standard: false) }),
        ("Restriction.ContentRestriction_r standard=true", { s, _ in _ = try Restriction.ContentRestriction_r(dataStream: &s, standard: true) }),
        ("Restriction.ContentRestriction_r standard=false", { s, _ in _ = try Restriction.ContentRestriction_r(dataStream: &s, standard: false) }),
        ("Restriction.CountRestriction standard=true", { s, _ in _ = try Restriction.CountRestriction(dataStream: &s, standard: true) }),
        ("Restriction.CountRestriction standard=false", { s, _ in _ = try Restriction.CountRestriction(dataStream: &s, standard: false) }),
        ("Restriction.ExistRestriction standard=true", { s, _ in _ = try Restriction.ExistRestriction(dataStream: &s, standard: true) }),
        ("Restriction.ExistRestriction standard=false", { s, _ in _ = try Restriction.ExistRestriction(dataStream: &s, standard: false) }),
        ("Restriction.ExistRestriction_r standard=true", { s, _ in _ = try Restriction.ExistRestriction_r(dataStream: &s, standard: true) }),
        ("Restriction.ExistRestriction_r standard=false", { s, _ in _ = try Restriction.ExistRestriction_r(dataStream: &s, standard: false) }),
        ("Restriction.NotRestriction standard=true", { s, _ in _ = try Restriction.NotRestriction(dataStream: &s, standard: true) }),
        ("Restriction.NotRestriction standard=false", { s, _ in _ = try Restriction.NotRestriction(dataStream: &s, standard: false) }),
        ("Restriction.NotRestriction_r standard=true", { s, _ in _ = try Restriction.NotRestriction_r(dataStream: &s, standard: true) }),
        ("Restriction.NotRestriction_r standard=false", { s, _ in _ = try Restriction.NotRestriction_r(dataStream: &s, standard: false) }),
        ("Restriction.OrRestriction standard=true", { s, _ in _ = try Restriction.OrRestriction(dataStream: &s, standard: true) }),
        ("Restriction.OrRestriction standard=false", { s, _ in _ = try Restriction.OrRestriction(dataStream: &s, standard: false) }),
        ("Restriction.OrRestriction_r standard=true", { s, _ in _ = try Restriction.OrRestriction_r(dataStream: &s, standard: true) }),
        ("Restriction.OrRestriction_r standard=false", { s, _ in _ = try Restriction.OrRestriction_r(dataStream: &s, standard: false) }),
        ("Restriction.PropertyRestriction standard=true", { s, _ in _ = try Restriction.PropertyRestriction(dataStream: &s, standard: true) }),
        ("Restriction.PropertyRestriction standard=false", { s, _ in _ = try Restriction.PropertyRestriction(dataStream: &s, standard: false) }),
        ("Restriction.PropertyRestriction_r standard=true", { s, _ in _ = try Restriction.PropertyRestriction_r(dataStream: &s, standard: true) }),
        ("Restriction.PropertyRestriction_r standard=false", { s, _ in _ = try Restriction.PropertyRestriction_r(dataStream: &s, standard: false) }),
        ("Restriction.SizeRestriction standard=true", { s, _ in _ = try Restriction.SizeRestriction(dataStream: &s, standard: true) }),
        ("Restriction.SizeRestriction standard=false", { s, _ in _ = try Restriction.SizeRestriction(dataStream: &s, standard: false) }),
        ("Restriction.SizeRestriction_r standard=true", { s, _ in _ = try Restriction.SizeRestriction_r(dataStream: &s, standard: true) }),
        ("Restriction.SizeRestriction_r standard=false", { s, _ in _ = try Restriction.SizeRestriction_r(dataStream: &s, standard: false) }),
        ("Restriction.SubObjectRestriction standard=true", { s, _ in _ = try Restriction.SubObjectRestriction(dataStream: &s, standard: true) }),
        ("Restriction.SubObjectRestriction standard=false", { s, _ in _ = try Restriction.SubObjectRestriction(dataStream: &s, standard: false) }),
        ("Restriction.SubObjectRestriction_r standard=true", { s, _ in _ = try Restriction.SubObjectRestriction_r(dataStream: &s, standard: true) }),
        ("Restriction.SubObjectRestriction_r standard=false", { s, _ in _ = try Restriction.SubObjectRestriction_r(dataStream: &s, standard: false) }),
        ("RuleAction standard=true", { s, _ in _ = try RuleAction(dataStream: &s, standard: true) }),
        ("RuleAction standard=false", { s, _ in _ = try RuleAction(dataStream: &s, standard: false) }),
        ("ScheduleInfoAppointmentTombstone", { s, _ in _ = try ScheduleInfoAppointmentTombstone(dataStream: &s) }),
        ("SearchFolderDefinition", { s, _ in _ = try SearchFolderDefinition(dataStream: &s) }),
        ("SearchFolderDefinition.AddressList", { s, _ in _ = try SearchFolderDefinition.AddressList(dataStream: &s) }),
        ("SearchFolderDefinition.AddressList.AddressEntry", { s, _ in _ = try SearchFolderDefinition.AddressList.AddressEntry(dataStream: &s) }),
        ("SearchFolderDefinition.PropertyValue", { s, _ in _ = try SearchFolderDefinition.PropertyValue(dataStream: &s) }),
        ("SearchFolderDefinition.Restriction", { s, _ in _ = try SearchFolderDefinition.Restriction(dataStream: &s) }),
        ("SearchFolderDefinition.Restriction.AndRestriction", { s, _ in _ = try SearchFolderDefinition.Restriction.AndRestriction(dataStream: &s) }),
        ("SearchFolderDefinition.Restriction.BitMaskRestriction", { s, _ in _ = try SearchFolderDefinition.Restriction.BitMaskRestriction(dataStream: &s) }),
        ("SearchFolderDefinition.Restriction.CommentRestriction", { s, _ in _ = try SearchFolderDefinition.Restriction.CommentRestriction(dataStream: &s) }),
        ("SearchFolderDefinition.Restriction.CompareRestriction", { s, _ in _ = try SearchFolderDefinition.Restriction.CompareRestriction(dataStream: &s) }),
        ("SearchFolderDefinition.Restriction.ContentRestriction", { s, _ in _ = try SearchFolderDefinition.Restriction.ContentRestriction(dataStream: &s) }),
        ("SearchFolderDefinition.Restriction.CountRestriction", { s, _ in _ = try SearchFolderDefinition.Restriction.CountRestriction(dataStream: &s) }),
        ("SearchFolderDefinition.Restriction.ExistRestriction", { s, _ in _ = try SearchFolderDefinition.Restriction.ExistRestriction(dataStream: &s) }),
        ("SearchFolderDefinition.Restriction.NotRestriction", { s, _ in _ = try SearchFolderDefinition.Restriction.NotRestriction(dataStream: &s) }),
        ("SearchFolderDefinition.Restriction.OrRestriction", { s, _ in _ = try SearchFolderDefinition.Restriction.OrRestriction(dataStream: &s) }),
        ("SearchFolderDefinition.Restriction.PropertyRestriction", { s, _ in _ = try SearchFolderDefinition.Restriction.PropertyRestriction(dataStream: &s) }),
        ("SerializedReplidGuidMap", { s, _ in _ = try SerializedReplidGuidMap(dataStream: &s) }),
        ("ServerEid", { s, _ in _ = try ServerEid(dataStream: &s) }),
        ("ServerId", { s, _ in _ = try ServerId(dataStream: &s) }),
        ("StartDateEtc", { s, _ in _ = try StartDateEtc(dataStream: &s) }),
        ("StoreEntryID", { s, g in _ = try StoreEntryID(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("TRow", { s, g in _ = try TRow(dataStream: &s, rowSetBasePosition: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("TRowSet", { s, _ in _ = try TRowSet(dataStream: &s) }),
        ("TZRule", { s, _ in _ = try TZRule(dataStream: &s) }),
        ("TaggedPropertyValue standard=true", { s, _ in _ = try TaggedPropertyValue(dataStream: &s, standard: true) }),
        ("TaggedPropertyValue standard=false", { s, _ in _ = try TaggedPropertyValue(dataStream: &s, standard: false) }),
        ("TimeZoneStruct", { s, _ in _ = try TimeZoneStruct(dataStream: &s) }),
        ("TypedPropertyValue standard=true", { s, _ in _ = try TypedPropertyValue(dataStream: &s, standard: true) }),
        ("TypedPropertyValue standard=false", { s, _ in _ = try TypedPropertyValue(dataStream: &s, standard: false) }),
        ("VerbStream", { s, _ in _ = try VerbStream(dataStream: &s) }),
        ("VoteOption", { s, _ in _ = try VoteOption(dataStream: &s) }),
        ("VoteOptionExtra", { s, _ in _ = try VoteOptionExtra(dataStream: &s) }),
        ("WrappedEntryId", { s, g in _ = try WrappedEntryId(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("XID", { s, g in _ = try XID(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
        ("getEntryID", { s, g in _ = try getEntryID(dataStream: &s, size: EveryParserFuzzTests.size(for: s, using: &g)) }),
    ]

    /// Sizes a damaged length field could give: negative, zero, too small, exact, past the end, and huge.
    static func size(for stream: DataStream, using g: inout Generator) -> Int {
        let remaining = stream.remainingCount
        let choices = [-1, -0x7FFF_FFFF, 0, 1, 2, 4, 8, 16, 22, 24, 46, 70, remaining, remaining - 1, remaining + 1,
                       remaining * 2, Int(Int32.max), Int(UInt32.max), Int.max, Int.min]
        return Bool.random(using: &g) ? choices.randomElement(using: &g)! : Int.random(in: -8...(remaining + 64), using: &g)
    }

    static func word(using g: inout Generator) -> UInt32 {
        return [0, 1, 0x3006, 0x3008, 0x3009, 0x7FFF_FFFF, 0xFFFF_FFFF, UInt32.random(in: 0...UInt32.max, using: &g)].randomElement(using: &g)!
    }

    static func contactType(using g: inout Generator) -> ContactAddressEntryID.ContactAddressBookType {
        return ContactAddressEntryID.ContactAddressBookType(rawValue: UInt32.random(in: 0...5, using: &g)) ?? .user
    }

    /// Every property type MAPI knows.
    static let propertyTypes: [PropertyType] = (0...UInt16.max).compactMap(PropertyType.init(rawValue:))

    func testEveryParserSurvivesDamagedInput() {
        let iterations = ProcessInfo.processInfo.environment["MAPI_FUZZ_ITERATIONS"].flatMap(Int.init) ?? 4
        let seeds = FuzzSeeds.all
        var executions = 0
        for (index, (_, parse)) in Self.parsers.enumerated() {
            var generator = Generator(state: 0xE7E2 &+ UInt64(index))
            for seed in seeds {
                var stream = DataStream(seed)
                _ = try? parse(&stream, &generator)
                for _ in 0..<iterations {
                    let other = seeds.randomElement(using: &generator)!
                    var mutated = DataStream(MutationFuzzTests.mutate(seed, splicing: other, using: &generator))
                    _ = try? parse(&mutated, &generator)
                    let random = (0..<Int.random(in: 0...96, using: &generator)).map { _ in UInt8.random(in: 0...255, using: &generator) }
                    var randomStream = DataStream(random)
                    _ = try? parse(&randomStream, &generator)
                    executions += 2
                }
            }
        }
        XCTAssertGreaterThan(executions, 0)
    }

    /// The list above has a parser for every public "init(dataStream: inout DataStream...)" in Sources/MAPI.
    func testTheListHasEveryParser() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/MAPI")
        guard let enumerator = FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil) else {
            throw XCTSkip("Sources aren't available")
        }
        var count = 0
        for case let url as URL in enumerator where url.pathExtension == "swift" {
            let text = try String(contentsOf: url, encoding: .utf8)
            count += text.components(separatedBy: "public init(dataStream: inout DataStream").count - 1
        }
        // Each "standard" parser is listed twice, once for each value; getEntryID isn't an initializer.
        let listed = Self.parsers.filter { !$0.0.hasSuffix("standard=false") && $0.0 != "getEntryID" }.count
        XCTAssertEqual(count, listed, "A parser was added or removed: update EveryParserFuzzTests.parsers.")
    }
}
