//
//  ParserHardeningTests.swift
//
//  Every parser that reads untrusted bytes must throw on bad input rather than trap, hang or
//  overflow the stack.
//

import DataStream
import Foundation
import XCTest
@testable import MAPI

final class ParserHardeningTests: XCTestCase {
    /// SplitMix64, so the inputs are the same on every run.
    struct SeededGenerator: RandomNumberGenerator {
        var state: UInt64

        mutating func next() -> UInt64 {
            state &+= 0x9E3779B97F4A7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
            z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
            return z ^ (z >> 31)
        }
    }

    /// Every top-level parser an accessor can reach, with the arguments accessors pass.
    static let parsers: [(String, (inout DataStream) throws -> Void)] = [
        ("AppointmentRecurrencePattern", { _ = try AppointmentRecurrencePattern(dataStream: &$0) }),
        ("AppointmentTimeZoneDefinition", { _ = try AppointmentTimeZoneDefinition(dataStream: &$0) }),
        ("BusinessCardDisplayDefinition", { _ = try BusinessCardDisplayDefinition(dataStream: &$0) }),
        ("ChangeHighlightStructure", { _ = try ChangeHighlightStructure(dataStream: &$0) }),
        ("ContactLinkEntry", { _ = try ContactLinkEntry(dataStream: &$0) }),
        ("DistListMemberInfo", { _ = try DistListMemberInfo(dataStream: &$0) }),
        ("DistributionListStream", { _ = try DistributionListStream(dataStream: &$0) }),
        ("EntryList", { _ = try EntryList(dataStream: &$0) }),
        ("ExtendedFolderFlags", { _ = try ExtendedFolderFlags(dataStream: &$0) }),
        ("ExtendedRuleMessageActions", { _ = try ExtendedRuleMessageActions(dataStream: &$0) }),
        ("ExtendedRuleMessageCondition", { _ = try ExtendedRuleMessageCondition(dataStream: &$0) }),
        ("FieldInfo", { _ = try FieldInfo(dataStream: &$0) }),
        ("FlatEntryList", { _ = try FlatEntryList(dataStream: &$0) }),
        ("GlobalObjectId", { _ = try GlobalObjectId(dataStream: &$0) }),
        ("NamedPropertyInformation", { _ = try NamedPropertyInformation(dataStream: &$0) }),
        ("PredecessorChangeList", { _ = try PredecessorChangeList(dataStream: &$0) }),
        ("PropertyName", { _ = try PropertyName(dataStream: &$0) }),
        ("RecurrencePattern", { _ = try RecurrencePattern(dataStream: &$0) }),
        ("ReportTag", { _ = try ReportTag(dataStream: &$0) }),
        ("ScheduleInfoAppointmentTombstone", { _ = try ScheduleInfoAppointmentTombstone(dataStream: &$0) }),
        ("SearchFolderDefinition", { _ = try SearchFolderDefinition(dataStream: &$0) }),
        ("SerializedReplidGuidMap", { _ = try SerializedReplidGuidMap(dataStream: &$0) }),
        ("TimeZoneStruct", { _ = try TimeZoneStruct(dataStream: &$0) }),
        ("TRowSet", { _ = try TRowSet(dataStream: &$0) }),
        ("VerbStream", { _ = try VerbStream(dataStream: &$0) }),
        ("Restriction-std", { _ = try Restriction(dataStream: &$0, standard: true) }),
        ("Restriction-ext", { _ = try Restriction(dataStream: &$0, standard: false) }),
        ("RuleAction-std", { _ = try RuleAction(dataStream: &$0, standard: true) }),
        ("RuleAction-ext", { _ = try RuleAction(dataStream: &$0, standard: false) }),
        ("TaggedPropertyValue", { _ = try TaggedPropertyValue(dataStream: &$0, standard: false) }),
        ("ConversationIndex", { _ = try ConversationIndex(dataStream: &$0, size: $0.count) }),
        ("XID", { _ = try XID(dataStream: &$0, size: $0.count) }),
        ("AdditionalRenEntryIdsEx", { _ = try AdditionalRenEntryIdsEx(dataStream: &$0, size: $0.count) }),
        ("ServerId", { _ = try ServerId(dataStream: &$0) }),
        ("StartDateEtc", { _ = try StartDateEtc(dataStream: &$0) }),
        ("TaggedPropertyValue-std", { _ = try TaggedPropertyValue(dataStream: &$0, standard: true) }),
        ("TypedPropertyValue-std", { _ = try TypedPropertyValue(dataStream: &$0, standard: true) }),
        ("TypedPropertyValue-ext", { _ = try TypedPropertyValue(dataStream: &$0, standard: false) }),
        ("getEntryID", { _ = try getEntryID(dataStream: &$0, size: $0.count) }),
    ]

    /// Random inputs, mostly built from small counts and boundary values so they get past the
    /// first few fields. Before DataStream 2.1.0, ChangeHighlightStructure, PredecessorChangeList
    /// and the extended RuleAction hung allocating gigabytes for a corrupt length.
    func testParsersThrowOnRandomInput() {
        let parsers = Self.parsers

        let interesting: [UInt8] = [0, 1, 2, 3, 4, 5, 8, 0x10, 0x7F, 0x80, 0xFE, 0xFF]
        for (seed, (name, parse)) in parsers.enumerated() {
            var generator = SeededGenerator(state: UInt64(seed))
            for iteration in 0..<1_000 {
                let count = Int.random(in: 0...(iteration % 10 == 0 ? 2_000 : 120), using: &generator)
                let bytes = (0..<count).map { _ -> UInt8 in
                    Int.random(in: 0..<3, using: &generator) == 0
                        ? UInt8.random(in: 0...255, using: &generator)
                        : interesting.randomElement(using: &generator)!
                }
                var stream = DataStream(bytes)
                XCTAssertNoThrow(try? parse(&stream), name)
            }
        }
    }

    /// NOT wraps one restriction, so a run of NOTs nests as deep as the input is long. Before the
    /// nesting limit, 100,000 of them overflowed the stack.
    private static let notStandard: [UInt8] = [0x02]
    private static let andStandard: [UInt8] = [0x00, 0x00, 0x00]
    private static let notSearch: [UInt8] = [0x02, 0x00, 0x00, 0x00]
    private static let andSearch: [UInt8] = [0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00]

    private func nested(_ wrapper: [UInt8], depth: Int, around inner: [UInt8]) -> DataStream {
        return DataStream(Array([[UInt8]](repeating: wrapper, count: depth).joined()) + inner)
    }

    func testDeeplyNestedRestrictionsThrow() {
        for depth in [RestrictionNesting.limit, 100_000, 1_000_000] {
            var standard = nested(Self.notStandard, depth: depth, around: Self.andStandard)
            XCTAssertThrowsError(try Restriction(dataStream: &standard, standard: true))
            var search = nested(Self.notSearch, depth: depth, around: Self.andSearch)
            XCTAssertThrowsError(try SearchFolderDefinition.Restriction(dataStream: &search))
        }
    }

    /// Secondary threads have far smaller stacks than the main thread.
    func testDeeplyNestedRestrictionsThrowOnASmallStack() {
        let done = expectation(description: "parsed")
        var threw = (standard: false, search: false)
        let thread = Thread {
            var standard = self.nested(Self.notStandard, depth: 1_000_000, around: Self.andStandard)
            threw.standard = (try? Restriction(dataStream: &standard, standard: true)) == nil
            var search = self.nested(Self.notSearch, depth: 1_000_000, around: Self.andSearch)
            threw.search = (try? SearchFolderDefinition.Restriction(dataStream: &search)) == nil
            done.fulfill()
        }
        thread.stackSize = 512 * 1024
        thread.start()
        wait(for: [done], timeout: 60)
        XCTAssertTrue(threw.standard)
        XCTAssertTrue(threw.search)
    }

    func testNestingWithinTheLimitParses() throws {
        // Parse a too-deep one first: the depth must be back to zero after it throws.
        var tooDeep = nested(Self.notStandard, depth: 1_000, around: Self.andStandard)
        XCTAssertThrowsError(try Restriction(dataStream: &tooDeep, standard: true))

        var standard = nested(Self.notStandard, depth: RestrictionNesting.limit - 1, around: Self.andStandard)
        var restriction = try Restriction(dataStream: &standard, standard: true)
        var levels = 1
        while let not = restriction.packet.payload as? Restriction.NotRestriction {
            restriction = not.restriction
            levels += 1
        }
        XCTAssertEqual(RestrictionNesting.limit, levels)
        XCTAssertEqual(0, standard.remainingCount)

        var search = nested(Self.notSearch, depth: RestrictionNesting.limit - 1, around: Self.andSearch)
        _ = try SearchFolderDefinition.Restriction(dataStream: &search)
        XCTAssertEqual(0, search.remainingCount)
    }

    static var allTests = [
        ("testParsersThrowOnRandomInput", testParsersThrowOnRandomInput),
        ("testDeeplyNestedRestrictionsThrow", testDeeplyNestedRestrictionsThrow),
        ("testDeeplyNestedRestrictionsThrowOnASmallStack", testDeeplyNestedRestrictionsThrowOnASmallStack),
        ("testNestingWithinTheLimitParses", testNestingWithinTheLimitParses),
    ]
}
