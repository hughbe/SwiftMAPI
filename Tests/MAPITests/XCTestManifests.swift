import XCTest

#if !canImport(ObjectiveC)
public func allTests() -> [XCTestCaseEntry] {
    return [
        testCase(MAPITests.allTests),
        testCase(EntryIDWriteTests.allTests),
        testCase(EntryIDHardeningTests.allTests),
        testCase(ParserHardeningTests.allTests),
        testCase(ConversionTests.allTests),
        testCase(CalendarSpecTests.allTests),
        testCase(EntryIDSpecTests.allTests),
        testCase(MessageSpecTests.allTests),
        testCase(ValueAndRuleSpecTests.allTests),
        testCase(SendableTests.allTests),
        testCase(MutationFuzzTests.allTests),
    ]
}
#endif
