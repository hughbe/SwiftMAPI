//
//  CalendarSpecTests.swift
//
//  Calendar structures checked against the examples in [MS-OXOCAL] section 4 and against
//  blobs built field by field from [MS-OXOCAL] section 2.2 and [MS-OXCMSG] 2.2.1.60.4.
//

import DataStream
import Foundation
import WindowsDataTypes
import XCTest
@testable import MAPI

final class CalendarSpecTests: XCTestCase {
    // MARK: - Helpers

    private func bytes(_ hex: String) -> [UInt8] {
        let hex = hex.filter { !$0.isWhitespace }
        precondition(hex.count % 2 == 0)
        var result: [UInt8] = []
        var index = hex.startIndex
        while index < hex.endIndex {
            let next = hex.index(index, offsetBy: 2)
            result.append(UInt8(hex[index..<next], radix: 16)!)
            index = next
        }

        return result
    }

    /// A UTC date, computed independently of the parsers' own conversions.
    private func utc(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0, _ second: Int = 0) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: second))!
    }

    private func assertSystemTime(_ actual: SYSTEMTIME, _ wYear: UInt16, _ wMonth: UInt16, _ wDayOfWeek: UInt16, _ wDay: UInt16, _ wHour: UInt16, _ wMinute: UInt16, _ wSecond: UInt16, _ wMilliseconds: UInt16, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(wYear, actual.wYear, file: file, line: line)
        XCTAssertEqual(wMonth, actual.wMonth, file: file, line: line)
        XCTAssertEqual(wDayOfWeek, actual.wDayOfWeek, file: file, line: line)
        XCTAssertEqual(wDay, actual.wDay, file: file, line: line)
        XCTAssertEqual(wHour, actual.wHour, file: file, line: line)
        XCTAssertEqual(wMinute, actual.wMinute, file: file, line: line)
        XCTAssertEqual(wSecond, actual.wSecond, file: file, line: line)
        XCTAssertEqual(wMilliseconds, actual.wMilliseconds, file: file, line: line)
    }

    private func assertNoOverrides(_ info: ExceptionInfo, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertNil(info.subjectLength, file: file, line: line)
        XCTAssertNil(info.subjectLength2, file: file, line: line)
        XCTAssertNil(info.subject, file: file, line: line)
        XCTAssertNil(info.meetingType, file: file, line: line)
        XCTAssertNil(info.reminderDelta, file: file, line: line)
        XCTAssertNil(info.reminderSet, file: file, line: line)
        XCTAssertNil(info.locationLength, file: file, line: line)
        XCTAssertNil(info.locationLength2, file: file, line: line)
        XCTAssertNil(info.location, file: file, line: line)
        XCTAssertNil(info.busyStatus, file: file, line: line)
        XCTAssertNil(info.attachment, file: file, line: line)
        XCTAssertNil(info.subType, file: file, line: line)
        XCTAssertNil(info.appointmentColor, file: file, line: line)
    }

    /// An ExtendedException with WriterVersion2 0x3009, an empty ChangeHighlight and no subject or location.
    private func assertMinimalExtendedException(_ exception: ExtendedException, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(4, exception.changeHighlight?.changeHighlightSize, file: file, line: line)
        XCTAssertEqual(ChangeHighlight(rawValue: 0), exception.changeHighlight?.changeHighlightValue, file: file, line: line)
        XCTAssertEqual([], exception.changeHighlight?.reserved, file: file, line: line)
        XCTAssertEqual(0, exception.reservedBlockEE1Size, file: file, line: line)
        XCTAssertEqual([], exception.reservedBlockEE1, file: file, line: line)
        XCTAssertNil(exception.startDateTime, file: file, line: line)
        XCTAssertNil(exception.endDateTime, file: file, line: line)
        XCTAssertNil(exception.originalStartDate, file: file, line: line)
        XCTAssertNil(exception.wideCharSubjectLength, file: file, line: line)
        XCTAssertNil(exception.wideCharSubject, file: file, line: line)
        XCTAssertNil(exception.wideCharLocationLength, file: file, line: line)
        XCTAssertNil(exception.wideCharLocation, file: file, line: line)
        XCTAssertNil(exception.reservedBlockEE2Size, file: file, line: line)
        XCTAssertNil(exception.reservedBlockEE2, file: file, line: line)
    }

    private func assertRecurrenceVersions(_ pattern: AppointmentRecurrencePattern, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(0x3004, pattern.recurrencePattern.readerVersion, file: file, line: line)
        XCTAssertEqual(0x3004, pattern.recurrencePattern.writerVersion, file: file, line: line)
        XCTAssertEqual(0x00003006, pattern.readerVersion2, file: file, line: line)
        XCTAssertEqual(0x00003009, pattern.writerVersion2, file: file, line: line)
        XCTAssertEqual(0, pattern.reservedBlock1Size, file: file, line: line)
        XCTAssertEqual([], pattern.reservedBlock1, file: file, line: line)
        XCTAssertEqual(0, pattern.reservedBlock2Size, file: file, line: line)
        XCTAssertEqual([], pattern.reservedBlock2, file: file, line: line)
    }

    // MARK: - [MS-OXOCAL] 4.1.1 Recurrence BLOB examples

    /// [MS-OXOCAL] 4.1.1.1 Weekly Recurrence BLOB Without Exceptions
    func testWeeklyRecurrenceWithoutExceptions() throws {
        var dataStream = DataStream(bytes("""
        043004300B2001000000C0210000010000000000000032000000222000000C0000000000000000000000000000008
        020BC0C20ADBC0C0630000009300000580200007602000000000000000000000000
        """))
        let pattern = try AppointmentRecurrencePattern(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)

        let recurrence = pattern.recurrencePattern
        assertRecurrenceVersions(pattern)
        XCTAssertEqual(.weekly, recurrence.recurFrequency)
        XCTAssertEqual(.week, recurrence.patternType)
        XCTAssertEqual(.default, recurrence.calendarType)
        XCTAssertEqual(8640, recurrence.firstDateTime)
        XCTAssertEqual(1, recurrence.period)
        XCTAssertEqual(0, recurrence.slidingFlag)
        // Monday (0x02) + Thursday (0x10) + Friday (0x20) = 0x32.
        let week = try XCTUnwrap(recurrence.patternTypeSpecific?.payload as? PatternTypeSpecificWeek)
        XCTAssertEqual(0x32, week.rawValue)
        XCTAssertEqual([.m, .th, .f], week)
        XCTAssertEqual(.endAfterNOccurences, recurrence.endType)
        XCTAssertEqual(12, recurrence.occurrenceCount)
        XCTAssertEqual(.sunday, recurrence.firstDOW)
        XCTAssertEqual(0, recurrence.deletedInstanceCount)
        XCTAssertEqual([], recurrence.deletedInstanceDates)
        XCTAssertEqual(0, recurrence.modifiedInstanceCount)
        XCTAssertEqual([], recurrence.modifiedInstanceDates)
        XCTAssertEqual(utc(2007, 3, 26), recurrence.startDate)
        XCTAssertEqual(utc(2007, 4, 20), recurrence.endDate)

        XCTAssertEqual(600, pattern.startTimeOffset)
        XCTAssertEqual(630, pattern.endTimeOffset)
        XCTAssertEqual(0, pattern.exceptionCount)
        XCTAssertEqual(0, pattern.exceptionInfo.count)
        XCTAssertEqual(0, pattern.extendedException.count)
    }

    private let weeklyWithExceptionsHex = """
    043004300B2001000000C0210000010000000000000032000000222000000C0000000000000001000000A096BC0C0
    1000000A096BC0C8020BC0C20ADBC0C0630000009300000580200007602000001003499BC0C5299BC0CF898BC0C11
    002200210053696D706C6520526563757272656E6365207769746820657863657074696F6E730800070033342F343
    13431000000000400000000000000000000003499BC0C5299BC0CF898BC0C2100530069006D0070006C0065002000
    52006500630075007200720065006E006300650020007700690074006800200065007800630065007000740069006
    F006E0073000700330034002F0034003100340031000000000000000000
    """

    /// [MS-OXOCAL] 4.1.1.2 Weekly Recurrence BLOB with Exceptions
    func testWeeklyRecurrenceWithExceptions() throws {
        let data = bytes(weeklyWithExceptionsHex)
        XCTAssertEqual(0x0106, data.count)
        var dataStream = DataStream(data)
        let pattern = try AppointmentRecurrencePattern(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)

        let recurrence = pattern.recurrencePattern
        assertRecurrenceVersions(pattern)
        XCTAssertEqual(.weekly, recurrence.recurFrequency)
        XCTAssertEqual(.week, recurrence.patternType)
        XCTAssertEqual(.default, recurrence.calendarType)
        XCTAssertEqual(8640, recurrence.firstDateTime)
        XCTAssertEqual(1, recurrence.period)
        XCTAssertEqual(0, recurrence.slidingFlag)
        XCTAssertEqual([.m, .th, .f], recurrence.patternTypeSpecific?.payload as? PatternTypeSpecificWeek)
        XCTAssertEqual(.endAfterNOccurences, recurrence.endType)
        XCTAssertEqual(12, recurrence.occurrenceCount)
        XCTAssertEqual(.sunday, recurrence.firstDOW)
        XCTAssertEqual(1, recurrence.deletedInstanceCount)
        XCTAssertEqual([utc(2007, 4, 16)], recurrence.deletedInstanceDates)
        XCTAssertEqual(1, recurrence.modifiedInstanceCount)
        XCTAssertEqual([utc(2007, 4, 16)], recurrence.modifiedInstanceDates)
        XCTAssertEqual(utc(2007, 3, 26), recurrence.startDate)
        XCTAssertEqual(utc(2007, 4, 20), recurrence.endDate)

        XCTAssertEqual(600, pattern.startTimeOffset)
        XCTAssertEqual(630, pattern.endTimeOffset)
        XCTAssertEqual(1, pattern.exceptionCount)

        XCTAssertEqual(1, pattern.exceptionInfo.count)
        let info = pattern.exceptionInfo[0]
        XCTAssertEqual(utc(2007, 4, 16, 11, 0), info.startDateTime)
        XCTAssertEqual(utc(2007, 4, 16, 11, 30), info.endDateTime)
        XCTAssertEqual(utc(2007, 4, 16, 10, 0), info.originalStartTime)
        XCTAssertEqual([.subject, .location], info.overrideFlags)
        XCTAssertEqual(0x22, info.subjectLength)
        XCTAssertEqual(0x21, info.subjectLength2)
        XCTAssertEqual("Simple Recurrence with exceptions", info.subject)
        XCTAssertNil(info.meetingType)
        XCTAssertNil(info.reminderDelta)
        XCTAssertNil(info.reminderSet)
        XCTAssertEqual(8, info.locationLength)
        XCTAssertEqual(7, info.locationLength2)
        XCTAssertEqual("34/4141", info.location)
        XCTAssertNil(info.busyStatus)
        XCTAssertNil(info.attachment)
        XCTAssertNil(info.subType)
        XCTAssertNil(info.appointmentColor)

        XCTAssertEqual(1, pattern.extendedException.count)
        let exception = pattern.extendedException[0]
        XCTAssertEqual(4, exception.changeHighlight?.changeHighlightSize)
        XCTAssertEqual(ChangeHighlight(rawValue: 0), exception.changeHighlight?.changeHighlightValue)
        XCTAssertEqual([], exception.changeHighlight?.reserved)
        XCTAssertEqual(0, exception.reservedBlockEE1Size)
        XCTAssertEqual([], exception.reservedBlockEE1)
        XCTAssertEqual(utc(2007, 4, 16, 11, 0), exception.startDateTime)
        XCTAssertEqual(utc(2007, 4, 16, 11, 30), exception.endDateTime)
        XCTAssertEqual(utc(2007, 4, 16, 10, 0), exception.originalStartDate)
        XCTAssertEqual(0x21, exception.wideCharSubjectLength)
        XCTAssertEqual("Simple Recurrence with exceptions", exception.wideCharSubject)
        XCTAssertEqual(7, exception.wideCharLocationLength)
        XCTAssertEqual("34/4141", exception.wideCharLocation)
        XCTAssertEqual(0, exception.reservedBlockEE2Size)
        XCTAssertEqual([], exception.reservedBlockEE2)
    }

    /// [MS-OXOCAL] 2.2.1.44.4: with WriterVersion2 0x00003008 (Outlook 2003) the ExtendedException has no ChangeHighlight.
    /// This is the 4.1.1.2 example rewritten that way.
    func testWriterVersion2_3008HasNoChangeHighlight() throws {
        var hex = weeklyWithExceptionsHex.filter { !$0.isWhitespace }
        hex = hex.replacingOccurrences(of: "0630000009300000", with: "0630000008300000")
        hex = hex.replacingOccurrences(of: "33342F34313431000000000400000000000000000000003499", with: "33342F3431343100000000000000003499")
        var dataStream = DataStream(bytes(hex))
        let pattern = try AppointmentRecurrencePattern(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)

        XCTAssertEqual(0x00003008, pattern.writerVersion2)
        let exception = pattern.extendedException[0]
        XCTAssertNil(exception.changeHighlight)
        XCTAssertEqual(0, exception.reservedBlockEE1Size)
        XCTAssertEqual(utc(2007, 4, 16, 11, 0), exception.startDateTime)
        XCTAssertEqual(utc(2007, 4, 16, 11, 30), exception.endDateTime)
        XCTAssertEqual(utc(2007, 4, 16, 10, 0), exception.originalStartDate)
        XCTAssertEqual("Simple Recurrence with exceptions", exception.wideCharSubject)
        XCTAssertEqual("34/4141", exception.wideCharLocation)
        XCTAssertEqual(0, exception.reservedBlockEE2Size)
    }

    /// [MS-OXOCAL] 4.1.1.3 Daily Recurrence BLOB with Exceptions
    func testDailyRecurrenceWithDeletedInstances() throws {
        let data = bytes("""
        043004300A2000000000A0050000E010000000000000212000000A0000000000000002000000A0C1DC0C80D2DC0C0
        0000000207EDC0C0016DD0C0630000009300000E0010000FE01000000000000000000000000
        """)
        XCTAssertEqual(0x0054, data.count)
        var dataStream = DataStream(data)
        let pattern = try AppointmentRecurrencePattern(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)

        let recurrence = pattern.recurrencePattern
        assertRecurrenceVersions(pattern)
        XCTAssertEqual(.daily, recurrence.recurFrequency)
        XCTAssertEqual(.day, recurrence.patternType)
        XCTAssertEqual(.default, recurrence.calendarType)
        XCTAssertEqual(1440, recurrence.firstDateTime)
        XCTAssertEqual(4320, recurrence.period)
        XCTAssertEqual(0, recurrence.slidingFlag)
        // 2.2.1.44.1.3: PatternTypeSpecific is zero bytes for a daily pattern.
        XCTAssertNil(recurrence.patternTypeSpecific)
        XCTAssertEqual(.endAfterDate, recurrence.endType)
        // The table in 4.1.1.3 says 0x0C, but the BLOB holds 0x0A.
        XCTAssertEqual(0x0A, recurrence.occurrenceCount)
        XCTAssertEqual(.sunday, recurrence.firstDOW)
        XCTAssertEqual(2, recurrence.deletedInstanceCount)
        XCTAssertEqual([utc(2011, 4, 19), utc(2011, 4, 22)], recurrence.deletedInstanceDates)
        XCTAssertEqual(0, recurrence.modifiedInstanceCount)
        XCTAssertEqual([], recurrence.modifiedInstanceDates)
        XCTAssertEqual(utc(2011, 4, 7), recurrence.startDate)
        XCTAssertEqual(utc(2011, 5, 4), recurrence.endDate)

        XCTAssertEqual(480, pattern.startTimeOffset)
        XCTAssertEqual(510, pattern.endTimeOffset)
        XCTAssertEqual(0, pattern.exceptionCount)
        XCTAssertEqual(0, pattern.exceptionInfo.count)
        XCTAssertEqual(0, pattern.extendedException.count)
    }

    /// [MS-OXOCAL] 4.1.1.4 N-Monthly Recurrence BLOB with Exceptions
    func testMonthNthRecurrenceWithExceptions() throws {
        let data = bytes("""
        043004300C200300000060AE000003000000000000004100000003000000222000000A00000000000000020000006
        028C50C4028C70C02000000002EC50C4028C70C8028C30C6027D50C063000000930000048030000FC030000020048
        31C50CFC31C50CA82BC50C0000882BC70C3C2CC70C882BC70C10000D000C006E6577206C6F636174696F6E0000000
        0040000000000000000000000040000000000000000000000882BC70C3C2CC70C882BC70C0C006E00650077002000
        6C006F0063006100740069006F006E000000000000000000
        """)
        XCTAssertEqual(0x00D2, data.count)
        var dataStream = DataStream(data)
        let pattern = try AppointmentRecurrencePattern(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)

        let recurrence = pattern.recurrencePattern
        assertRecurrenceVersions(pattern)
        XCTAssertEqual(.monthly, recurrence.recurFrequency)
        XCTAssertEqual(.monthNth, recurrence.patternType)
        XCTAssertEqual(.default, recurrence.calendarType)
        XCTAssertEqual(44640, recurrence.firstDateTime)
        XCTAssertEqual(3, recurrence.period)
        XCTAssertEqual(0, recurrence.slidingFlag)
        // Saturday (0x40) and Sunday (0x01), third occurrence.
        let monthNth = try XCTUnwrap(recurrence.patternTypeSpecific?.payload as? PatternTypeSpecificMonthNth)
        XCTAssertEqual(0x41, monthNth.flags.rawValue)
        XCTAssertEqual([.sa, .su], monthNth.flags)
        XCTAssertEqual(.third, monthNth.n)
        XCTAssertEqual(.endAfterNOccurences, recurrence.endType)
        XCTAssertEqual(10, recurrence.occurrenceCount)
        XCTAssertEqual(.sunday, recurrence.firstDOW)
        XCTAssertEqual(2, recurrence.deletedInstanceCount)
        XCTAssertEqual([utc(2008, 5, 10), utc(2008, 8, 9)], recurrence.deletedInstanceDates)
        XCTAssertEqual(2, recurrence.modifiedInstanceCount)
        XCTAssertEqual([utc(2008, 5, 11), utc(2008, 8, 9)], recurrence.modifiedInstanceDates)
        XCTAssertEqual(utc(2008, 2, 9), recurrence.startDate)
        XCTAssertEqual(utc(2010, 5, 8), recurrence.endDate)

        XCTAssertEqual(840, pattern.startTimeOffset)
        XCTAssertEqual(1020, pattern.endTimeOffset)
        XCTAssertEqual(2, pattern.exceptionCount)

        XCTAssertEqual(2, pattern.exceptionInfo.count)
        let info1 = pattern.exceptionInfo[0]
        XCTAssertEqual(utc(2008, 5, 11, 14, 0), info1.startDateTime)
        XCTAssertEqual(utc(2008, 5, 11, 17, 0), info1.endDateTime)
        XCTAssertEqual(utc(2008, 5, 10, 14, 0), info1.originalStartTime)
        XCTAssertEqual([], info1.overrideFlags)
        assertNoOverrides(info1)

        let info2 = pattern.exceptionInfo[1]
        XCTAssertEqual(utc(2008, 8, 9, 14, 0), info2.startDateTime)
        XCTAssertEqual(utc(2008, 8, 9, 17, 0), info2.endDateTime)
        XCTAssertEqual(utc(2008, 8, 9, 14, 0), info2.originalStartTime)
        XCTAssertEqual([.location], info2.overrideFlags)
        XCTAssertNil(info2.subjectLength)
        XCTAssertNil(info2.subjectLength2)
        XCTAssertNil(info2.subject)
        XCTAssertNil(info2.meetingType)
        XCTAssertNil(info2.reminderDelta)
        XCTAssertNil(info2.reminderSet)
        XCTAssertEqual(0x0D, info2.locationLength)
        XCTAssertEqual(0x0C, info2.locationLength2)
        XCTAssertEqual("new location", info2.location)
        XCTAssertNil(info2.busyStatus)
        XCTAssertNil(info2.attachment)
        XCTAssertNil(info2.subType)
        XCTAssertNil(info2.appointmentColor)

        XCTAssertEqual(2, pattern.extendedException.count)
        assertMinimalExtendedException(pattern.extendedException[0])

        let exception2 = pattern.extendedException[1]
        XCTAssertEqual(4, exception2.changeHighlight?.changeHighlightSize)
        XCTAssertEqual(ChangeHighlight(rawValue: 0), exception2.changeHighlight?.changeHighlightValue)
        XCTAssertEqual([], exception2.changeHighlight?.reserved)
        XCTAssertEqual(0, exception2.reservedBlockEE1Size)
        XCTAssertEqual([], exception2.reservedBlockEE1)
        XCTAssertEqual(utc(2008, 8, 9, 14, 0), exception2.startDateTime)
        XCTAssertEqual(utc(2008, 8, 9, 17, 0), exception2.endDateTime)
        XCTAssertEqual(utc(2008, 8, 9, 14, 0), exception2.originalStartDate)
        XCTAssertNil(exception2.wideCharSubjectLength)
        XCTAssertNil(exception2.wideCharSubject)
        XCTAssertEqual(12, exception2.wideCharLocationLength)
        XCTAssertEqual("new location", exception2.wideCharLocation)
        XCTAssertEqual(0, exception2.reservedBlockEE2Size)
        XCTAssertEqual([], exception2.reservedBlockEE2)
    }

    /// [MS-OXOCAL] 4.1.1.5 Yearly Recurrence BLOB with Exceptions
    func testYearlyRecurrenceWithExceptions() throws {
        let data = bytes("""
        043004300D200200000040FA01000C0000000000000013000000232000000A000000000000000100000060CCE40C0
        1000000A0D7E40CA0C1DC0CDF80E95A0630000009300000E0010000FE010000010080D9E40C9ED9E40C40CEE40C00
        000000000004000000000000000000000000000000
        """)
        XCTAssertEqual(0x0072, data.count)
        var dataStream = DataStream(data)
        let pattern = try AppointmentRecurrencePattern(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)

        let recurrence = pattern.recurrencePattern
        assertRecurrenceVersions(pattern)
        XCTAssertEqual(.yearly, recurrence.recurFrequency)
        XCTAssertEqual(.month, recurrence.patternType)
        XCTAssertEqual(.default, recurrence.calendarType)
        XCTAssertEqual(129_600, recurrence.firstDateTime)
        XCTAssertEqual(12, recurrence.period)
        XCTAssertEqual(0, recurrence.slidingFlag)
        XCTAssertEqual(19, (recurrence.patternTypeSpecific?.payload as? PatternTypeSpecificMonth)?.day)
        XCTAssertEqual(.neverEnd, recurrence.endType)
        XCTAssertEqual(10, recurrence.occurrenceCount)
        XCTAssertEqual(.sunday, recurrence.firstDOW)
        XCTAssertEqual(1, recurrence.deletedInstanceCount)
        XCTAssertEqual([utc(2012, 4, 19)], recurrence.deletedInstanceDates)
        XCTAssertEqual(1, recurrence.modifiedInstanceCount)
        XCTAssertEqual([utc(2012, 4, 21)], recurrence.modifiedInstanceDates)
        XCTAssertEqual(utc(2011, 4, 19), recurrence.startDate)
        // 0x5AE980DF: no end date (12/31/4500 11:59 P.M.).
        XCTAssertEqual(utc(4500, 12, 31, 23, 59), recurrence.endDate)

        XCTAssertEqual(480, pattern.startTimeOffset)
        XCTAssertEqual(510, pattern.endTimeOffset)
        XCTAssertEqual(1, pattern.exceptionCount)

        XCTAssertEqual(1, pattern.exceptionInfo.count)
        let info = pattern.exceptionInfo[0]
        XCTAssertEqual(utc(2012, 4, 21, 8, 0), info.startDateTime)
        XCTAssertEqual(utc(2012, 4, 21, 8, 30), info.endDateTime)
        XCTAssertEqual(utc(2012, 4, 19, 8, 0), info.originalStartTime)
        XCTAssertEqual([], info.overrideFlags)
        assertNoOverrides(info)

        XCTAssertEqual(1, pattern.extendedException.count)
        assertMinimalExtendedException(pattern.extendedException[0])
    }

    /// [MS-OXOCAL] 4.1.1.6 Yearly Hebrew Lunar Recurrence BLOB with Exceptions
    func testYearlyHebrewLunarRecurrenceWithExceptions() throws {
        let data = bytes("""
        043004300D200200080080750A000C0000000000000003000000232000000A0000000000000001000000207EDC0C0
        1000000207EDC0C6074C40CDF80E95A0630000009300000E0010000FE01000001000080DC0C1E80DC0C0080DC0C24
        023C000000010000000000000004000000000000000000000000000000
        """)
        XCTAssertEqual(0x007A, data.count)
        var dataStream = DataStream(data)
        let pattern = try AppointmentRecurrencePattern(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)

        let recurrence = pattern.recurrencePattern
        assertRecurrenceVersions(pattern)
        XCTAssertEqual(.yearly, recurrence.recurFrequency)
        XCTAssertEqual(.month, recurrence.patternType)
        XCTAssertEqual(.hebrew, recurrence.calendarType)
        XCTAssertEqual(685_440, recurrence.firstDateTime)
        XCTAssertEqual(12, recurrence.period)
        XCTAssertEqual(0, recurrence.slidingFlag)
        XCTAssertEqual(3, (recurrence.patternTypeSpecific?.payload as? PatternTypeSpecificMonth)?.day)
        XCTAssertEqual(.neverEnd, recurrence.endType)
        XCTAssertEqual(10, recurrence.occurrenceCount)
        XCTAssertEqual(.sunday, recurrence.firstDOW)
        XCTAssertEqual(1, recurrence.deletedInstanceCount)
        XCTAssertEqual([utc(2011, 4, 7)], recurrence.deletedInstanceDates)
        XCTAssertEqual(1, recurrence.modifiedInstanceCount)
        XCTAssertEqual([utc(2011, 4, 7)], recurrence.modifiedInstanceDates)
        XCTAssertEqual(utc(2008, 4, 8), recurrence.startDate)
        XCTAssertEqual(utc(4500, 12, 31, 23, 59), recurrence.endDate)

        XCTAssertEqual(480, pattern.startTimeOffset)
        XCTAssertEqual(510, pattern.endTimeOffset)
        XCTAssertEqual(1, pattern.exceptionCount)

        XCTAssertEqual(1, pattern.exceptionInfo.count)
        let info = pattern.exceptionInfo[0]
        XCTAssertEqual(utc(2011, 4, 7, 8, 0), info.startDateTime)
        XCTAssertEqual(utc(2011, 4, 7, 8, 30), info.endDateTime)
        XCTAssertEqual(utc(2011, 4, 7, 8, 0), info.originalStartTime)
        XCTAssertEqual(0x0224, info.overrideFlags.rawValue)
        XCTAssertEqual([.reminderDelta, .busyStatus, .exceptionalBody], info.overrideFlags)
        XCTAssertNil(info.subjectLength)
        XCTAssertNil(info.subjectLength2)
        XCTAssertNil(info.subject)
        XCTAssertNil(info.meetingType)
        XCTAssertEqual(60, info.reminderDelta)
        XCTAssertNil(info.reminderSet)
        XCTAssertNil(info.locationLength)
        XCTAssertNil(info.locationLength2)
        XCTAssertNil(info.location)
        XCTAssertEqual(.tentative, info.busyStatus)
        XCTAssertNil(info.attachment)
        XCTAssertNil(info.subType)
        XCTAssertNil(info.appointmentColor)

        XCTAssertEqual(1, pattern.extendedException.count)
        assertMinimalExtendedException(pattern.extendedException[0])
    }

    /// [MS-OXOCAL] 2.2.1.44.5: ExceptionCount MUST equal ModifiedInstanceCount.
    func testExceptionCountMustMatchModifiedInstanceCount() {
        var hex = weeklyWithExceptionsHex.filter { !$0.isWhitespace }
        // ExceptionCount 1 -> 2.
        hex = hex.replacingOccurrences(of: "76020000010034", with: "76020000020034")
        var dataStream = DataStream(bytes(hex))
        XCTAssertThrowsError(try AppointmentRecurrencePattern(dataStream: &dataStream))
    }

    // MARK: - [MS-OXOCAL] 2.2.1.44.1 RecurrencePattern (pattern-type-specific union)

    private func recurrencePattern(frequency: String, patternType: String, calendarType: String = "0000", slidingFlag: String = "00000000", patternTypeSpecific: String, endType: String = "23200000", firstDOW: String = "00000000") -> [UInt8] {
        return bytes("04300430" + frequency + patternType + calendarType + "00000000" + "01000000" + slidingFlag
                     + patternTypeSpecific + endType + "0A000000" + firstDOW
                     + "00000000" + "00000000" + "207EDC0C" + "DF80E95A")
    }

    /// [MS-OXOCAL] 2.2.1.44.1.5: MonthEnd, HjMonth and HjMonthEnd use the 4-byte Day form.
    func testMonthPatternTypes() throws {
        for (raw, expected) in [("0400", RecurrencePattern.PatternType.monthEnd), ("0A00", .hjMonth), ("0C00", .hjMonthEnd)] {
            var dataStream = DataStream(recurrencePattern(frequency: "0C20", patternType: raw, patternTypeSpecific: "1F000000"))
            let recurrence = try RecurrencePattern(dataStream: &dataStream)
            XCTAssertEqual(0, dataStream.remainingCount)
            XCTAssertEqual(expected, recurrence.patternType)
            XCTAssertEqual(.monthly, recurrence.recurFrequency)
            XCTAssertEqual(.default, recurrence.calendarType)
            XCTAssertEqual(31, (recurrence.patternTypeSpecific?.payload as? PatternTypeSpecificMonth)?.day)
            XCTAssertEqual(.neverEnd, recurrence.endType)
            XCTAssertEqual(utc(2011, 4, 7), recurrence.startDate)
            XCTAssertEqual(utc(4500, 12, 31, 23, 59), recurrence.endDate)
        }
    }

    /// [MS-OXOCAL] 2.2.1.44.1.6: HjMonthNth uses the MonthNth form. 0x3E is every weekday (M, Tu, W, Th, F).
    func testHjMonthNthWeekdays() throws {
        var dataStream = DataStream(recurrencePattern(frequency: "0D20", patternType: "0B00", patternTypeSpecific: "3E000000" + "05000000", endType: "FFFFFFFF", firstDOW: "01000000"))
        let recurrence = try RecurrencePattern(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual(.yearly, recurrence.recurFrequency)
        XCTAssertEqual(.hjMonthNth, recurrence.patternType)
        let monthNth = try XCTUnwrap(recurrence.patternTypeSpecific?.payload as? PatternTypeSpecificMonthNth)
        XCTAssertEqual([.m, .tu, .w, .th, .f], monthNth.flags)
        XCTAssertFalse(monthNth.flags.contains(.sa))
        XCTAssertFalse(monthNth.flags.contains(.su))
        XCTAssertEqual(.last, monthNth.n)
        // "Never end SHOULD be 0x00002023 but can be 0xFFFFFFFF".
        XCTAssertEqual(.neverEnd2, recurrence.endType)
        XCTAssertEqual(.monday, recurrence.firstDOW)
    }

    /// Tasks ([MS-OXOTASK] 2.2.2.2.15) use a bare RecurrencePattern with SlidingFlag set.
    func testStandaloneRecurrencePatternWithSlidingFlag() throws {
        var dataStream = DataStream(recurrencePattern(frequency: "0B20", patternType: "0100", calendarType: "0100", slidingFlag: "01000000", patternTypeSpecific: "41000000"))
        let recurrence = try RecurrencePattern(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual(.weekly, recurrence.recurFrequency)
        XCTAssertEqual(.week, recurrence.patternType)
        XCTAssertEqual(.gregorian, recurrence.calendarType)
        XCTAssertEqual(1, recurrence.slidingFlag)
        XCTAssertEqual([.sa, .su], recurrence.patternTypeSpecific?.payload as? PatternTypeSpecificWeek)
    }

    func testDayOfWeekBits() {
        // [MS-OXOCAL] 2.2.1.44.1.4: Su is the low bit, Sa is 0x40 and X is the unused top bit.
        XCTAssertEqual(0x01, PatternTypeSpecificWeek.su.rawValue)
        XCTAssertEqual(0x02, PatternTypeSpecificWeek.m.rawValue)
        XCTAssertEqual(0x04, PatternTypeSpecificWeek.tu.rawValue)
        XCTAssertEqual(0x08, PatternTypeSpecificWeek.w.rawValue)
        XCTAssertEqual(0x10, PatternTypeSpecificWeek.th.rawValue)
        XCTAssertEqual(0x20, PatternTypeSpecificWeek.f.rawValue)
        XCTAssertEqual(0x40, PatternTypeSpecificWeek.sa.rawValue)
        XCTAssertEqual(0x80, PatternTypeSpecificWeek.x.rawValue)
        XCTAssertEqual(0x01, PatternTypeSpecificMonthNth.Flags.su.rawValue)
        XCTAssertEqual(0x02, PatternTypeSpecificMonthNth.Flags.m.rawValue)
        XCTAssertEqual(0x04, PatternTypeSpecificMonthNth.Flags.tu.rawValue)
        XCTAssertEqual(0x08, PatternTypeSpecificMonthNth.Flags.w.rawValue)
        XCTAssertEqual(0x10, PatternTypeSpecificMonthNth.Flags.th.rawValue)
        XCTAssertEqual(0x20, PatternTypeSpecificMonthNth.Flags.f.rawValue)
        XCTAssertEqual(0x40, PatternTypeSpecificMonthNth.Flags.sa.rawValue)
        XCTAssertEqual(0x80, PatternTypeSpecificMonthNth.Flags.x.rawValue)
        XCTAssertEqual("[.sa, .m]", PatternTypeSpecificWeek(rawValue: 0x42).stringRepresentation)
    }

    func testInvalidRecurrencePatternValuesThrow() {
        // PatternType 0x0005 is not defined.
        var dataStream = DataStream(recurrencePattern(frequency: "0C20", patternType: "0500", patternTypeSpecific: "01000000"))
        XCTAssertThrowsError(try RecurrencePattern(dataStream: &dataStream))

        // N MUST be 1-5.
        dataStream = DataStream(recurrencePattern(frequency: "0C20", patternType: "0300", patternTypeSpecific: "01000000" + "06000000"))
        XCTAssertThrowsError(try RecurrencePattern(dataStream: &dataStream))

        // CalendarType 0x000D is not defined.
        dataStream = DataStream(recurrencePattern(frequency: "0C20", patternType: "0200", calendarType: "0D00", patternTypeSpecific: "01000000"))
        XCTAssertThrowsError(try RecurrencePattern(dataStream: &dataStream))
    }

    // MARK: - [MS-OXOCAL] 2.2.1.44.2 ExceptionInfo

    func testExceptionInfoWithEveryOverride() throws {
        var dataStream = DataStream(bytes("""
        3499BC0C 5299BC0C F898BC0C FF03
        0200 0100 41
        03000000 0F000000 01000000
        0300 0200 526D
        02000000 01000000 01000000 05000000
        """))
        let info = try ExceptionInfo(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual(utc(2007, 4, 16, 11, 0), info.startDateTime)
        XCTAssertEqual(utc(2007, 4, 16, 11, 30), info.endDateTime)
        XCTAssertEqual(utc(2007, 4, 16, 10, 0), info.originalStartTime)
        XCTAssertEqual(.all, info.overrideFlags)
        XCTAssertEqual(2, info.subjectLength)
        XCTAssertEqual(1, info.subjectLength2)
        XCTAssertEqual("A", info.subject)
        XCTAssertEqual([.meeting, .received], info.meetingType)
        XCTAssertEqual(15, info.reminderDelta)
        XCTAssertEqual(1, info.reminderSet)
        XCTAssertEqual(3, info.locationLength)
        XCTAssertEqual(2, info.locationLength2)
        XCTAssertEqual("Rm", info.location)
        XCTAssertEqual(.busy, info.busyStatus)
        XCTAssertEqual(1, info.attachment)
        XCTAssertEqual(1, info.subType)
        XCTAssertEqual(5, info.appointmentColor)
    }

    /// SubjectLength2 and LocationLength2 are the byte counts of Subject and Location.
    func testExceptionInfoEmptySubjectUsesSubjectLength2() throws {
        var dataStream = DataStream(bytes("3499BC0C 5299BC0C F898BC0C 0100 0100 0000"))
        let info = try ExceptionInfo(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual(1, info.subjectLength)
        XCTAssertEqual(0, info.subjectLength2)
        XCTAssertEqual("", info.subject)
    }

    // MARK: - [MS-OXOCAL] 2.2.1.44.3 ChangeHighlight and 2.2.1.44.4 ExtendedException

    func testChangeHighlightWithReservedBytes() throws {
        var dataStream = DataStream(bytes("08000000 11000000 AABBCCDD 00000000"))
        let exception = try ExtendedException(dataStream: &dataStream, writerVersion: 0x00003009, overrideFlags: [.busyStatus])
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual(8, exception.changeHighlight?.changeHighlightSize)
        XCTAssertEqual([.startChanged, .subjectChanged], exception.changeHighlight?.changeHighlightValue)
        XCTAssertEqual([0xAA, 0xBB, 0xCC, 0xDD], exception.changeHighlight?.reserved)
        XCTAssertEqual(0, exception.reservedBlockEE1Size)
        XCTAssertEqual([], exception.reservedBlockEE1)
        XCTAssertNil(exception.startDateTime)
        XCTAssertNil(exception.reservedBlockEE2Size)
    }

    func testChangeHighlightSizeSmallerThanValueThrows() {
        // ChangeHighlightSize covers the 4-byte ChangeHighlightValue.
        var dataStream = DataStream(bytes("02000000 11000000 00000000"))
        XCTAssertThrowsError(try ChangeHighlightStructure(dataStream: &dataStream))
    }

    func testExtendedExceptionSubjectOnlyWithReservedBlockEE2() throws {
        // WriterVersion2 0x3008: no ChangeHighlight. ReservedBlockEE2 is not required to be empty.
        var dataStream = DataStream(bytes("00000000 3499BC0C 5299BC0C F898BC0C 0200 48006900 03000000 010203"))
        let exception = try ExtendedException(dataStream: &dataStream, writerVersion: 0x00003008, overrideFlags: [.subject])
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertNil(exception.changeHighlight)
        XCTAssertEqual(0, exception.reservedBlockEE1Size)
        XCTAssertEqual([], exception.reservedBlockEE1)
        XCTAssertEqual(utc(2007, 4, 16, 11, 0), exception.startDateTime)
        XCTAssertEqual(utc(2007, 4, 16, 11, 30), exception.endDateTime)
        XCTAssertEqual(utc(2007, 4, 16, 10, 0), exception.originalStartDate)
        XCTAssertEqual(2, exception.wideCharSubjectLength)
        XCTAssertEqual("Hi", exception.wideCharSubject)
        XCTAssertNil(exception.wideCharLocationLength)
        XCTAssertNil(exception.wideCharLocation)
        XCTAssertEqual(3, exception.reservedBlockEE2Size)
        XCTAssertEqual([0x01, 0x02, 0x03], exception.reservedBlockEE2)
    }

    func testExtendedExceptionReservedBlockEE1MustBeEmpty() {
        // ReservedBlockEE1Size "MUST be set to zero".
        var dataStream = DataStream(bytes("04000000 00000000 01000000 00"))
        XCTAssertThrowsError(try ExtendedException(dataStream: &dataStream, writerVersion: 0x00003009, overrideFlags: []))
    }

    // MARK: - [MS-OXOCAL] 4.1.2 Global Object ID examples

    private let globalObjectIdHex = """
    040000008200E00074C5B7101A82E00807D803195025D461E473C8010000000000000000100000002A5844B3A444F
    74A9C246C60886F116B
    """

    private let globalObjectIdByteArrayID: [UInt8] = [0x04, 0x00, 0x00, 0x00, 0x82, 0x00, 0xE0, 0x00, 0x74, 0xC5, 0xB7, 0x10, 0x1A, 0x82, 0xE0, 0x08]
    private let globalObjectIdData: [UInt8] = [0x2A, 0x58, 0x44, 0xB3, 0xA4, 0x44, 0xF7, 0x4A, 0x9C, 0x24, 0x6C, 0x60, 0x88, 0x6F, 0x11, 0x6B]

    /// [MS-OXOCAL] 4.1.2.1 PidLidGlobalObjectId
    func testGlobalObjectId() throws {
        let data = bytes(globalObjectIdHex)
        XCTAssertEqual(56, data.count)
        var dataStream = DataStream(data)
        let id = try GlobalObjectId(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual(globalObjectIdByteArrayID, id.byteArrayID)
        XCTAssertEqual(0x07, id.yh)
        XCTAssertEqual(0xD8, id.yl)
        XCTAssertEqual(2008, id.year)
        XCTAssertEqual(3, id.m)
        XCTAssertEqual(25, id.d)
        // The FILETIME is 128480014111090000: 51.109 seconds.
        XCTAssertEqual(utc(2008, 2, 20, 17, 16, 51).addingTimeInterval(0.109).timeIntervalSinceReferenceDate, id.creationTime.timeIntervalSinceReferenceDate, accuracy: 1e-6)
        XCTAssertEqual(0, id.x)
        XCTAssertEqual(16, id.size)
        XCTAssertEqual(globalObjectIdData, id.data)
    }

    /// [MS-OXOCAL] 4.1.2.2 PidLidCleanGlobalObjectId
    func testCleanGlobalObjectId() throws {
        var dataStream = DataStream(bytes("""
        040000008200E00074C5B7101A82E008000000005025D461E473C8010000000000000000100000002A5844B3A444F
        74A9C246C60886F116B
        """))
        let id = try GlobalObjectId(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual(globalObjectIdByteArrayID, id.byteArrayID)
        XCTAssertEqual(0, id.yh)
        XCTAssertEqual(0, id.yl)
        XCTAssertEqual(0, id.year)
        XCTAssertEqual(0, id.m)
        XCTAssertEqual(0, id.d)
        // The FILETIME is 128480014111090000: 51.109 seconds.
        XCTAssertEqual(utc(2008, 2, 20, 17, 16, 51).addingTimeInterval(0.109).timeIntervalSinceReferenceDate, id.creationTime.timeIntervalSinceReferenceDate, accuracy: 1e-6)
        XCTAssertEqual(0, id.x)
        XCTAssertEqual(16, id.size)
        XCTAssertEqual(globalObjectIdData, id.data)
    }

    func testGlobalObjectIdReservedXMustBeZero() {
        // X is 8 bytes; a non-zero byte at its end must be seen.
        var hex = globalObjectIdHex.filter { !$0.isWhitespace }
        hex = hex.replacingOccurrences(of: "C801000000000000000010000000", with: "C801000000000000000110000000")
        var dataStream = DataStream(bytes(hex))
        XCTAssertThrowsError(try GlobalObjectId(dataStream: &dataStream))
    }

    // MARK: - [MS-OXOCAL] 4.1.4 and 4.1.5 time zones

    /// [MS-OXOCAL] 4.1.4 PidLidAppointmentTimeZoneDefinitionRecur BLOB
    func testAppointmentTimeZoneDefinition() throws {
        let data = bytes("""
        0201300002001500500061006300690066006900630020005300740061006E0064006100720064002000540069006
        D006500020002013E000000D6070000000000000000000000000000E001000000000000C4FFFFFF00000A00000005
        0002000000000000000000040000000100020000000000000002013E000200D707000000000000000000000000000
        0E001000000000000C4FFFFFF00000B0000000100020000000000000000000300000002000200000000000000
        """)
        XCTAssertEqual(184, data.count)
        var dataStream = DataStream(data)
        let definition = try AppointmentTimeZoneDefinition(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual(0x02, definition.majorVersion)
        XCTAssertEqual(0x01, definition.minorVersion)
        XCTAssertEqual(48, definition.cbHeader)
        XCTAssertEqual(0x0002, definition.reserved)
        XCTAssertEqual(21, definition.cchKeyName)
        XCTAssertEqual("Pacific Standard Time", definition.keyName)
        XCTAssertEqual(2, definition.cRules)
        XCTAssertEqual(2, definition.rules.count)

        let rule1 = definition.rules[0]
        XCTAssertEqual(0x02, rule1.majorVersion)
        XCTAssertEqual(0x01, rule1.minorVersion)
        XCTAssertEqual(0x003E, rule1.reserved)
        XCTAssertEqual([], rule1.flags)
        XCTAssertEqual(2006, rule1.wYear)
        XCTAssertEqual([UInt8](repeating: 0, count: 14), rule1.x)
        XCTAssertEqual(480, rule1.lBias)
        XCTAssertEqual(0, rule1.lStandardBias)
        XCTAssertEqual(-60, rule1.lDaylightBias)
        assertSystemTime(rule1.stStandardDate, 0, 10, 0, 5, 2, 0, 0, 0)
        assertSystemTime(rule1.stDaylightDate, 0, 4, 0, 1, 2, 0, 0, 0)

        let rule2 = definition.rules[1]
        XCTAssertEqual(0x02, rule2.majorVersion)
        XCTAssertEqual(0x01, rule2.minorVersion)
        XCTAssertEqual(0x003E, rule2.reserved)
        XCTAssertEqual([.effectiveTzReg], rule2.flags)
        XCTAssertEqual(2007, rule2.wYear)
        XCTAssertEqual([UInt8](repeating: 0, count: 14), rule2.x)
        XCTAssertEqual(480, rule2.lBias)
        XCTAssertEqual(0, rule2.lStandardBias)
        XCTAssertEqual(-60, rule2.lDaylightBias)
        assertSystemTime(rule2.stStandardDate, 0, 11, 0, 1, 2, 0, 0, 0)
        assertSystemTime(rule2.stDaylightDate, 0, 3, 0, 2, 2, 0, 0, 0)
    }

    func testTZRuleFlagBits() throws {
        // [MS-OXOCAL] 2.2.1.41.1: both flags set is 0x0003; 2.2.1.42: E alone is 0x0002.
        XCTAssertEqual(0x0001, TZRuleFlags.recurCurrentTzReg.rawValue)
        XCTAssertEqual(0x0002, TZRuleFlags.effectiveTzReg.rawValue)
        // A negative lBias (east of UTC): UTC+05:00 is -300 (0xFFFFFED4).
        var dataStream = DataStream(bytes("02013E00 0300 4106 0000000000000000000000000000 D4FEFFFF 00000000 00000000" + String(repeating: "00", count: 32)))
        let rule = try TZRule(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual([.recurCurrentTzReg, .effectiveTzReg], rule.flags)
        XCTAssertEqual(1601, rule.wYear)
        XCTAssertEqual(-300, rule.lBias)
        XCTAssertEqual(0, rule.lStandardBias)
        XCTAssertEqual(0, rule.lDaylightBias)
        assertSystemTime(rule.stStandardDate, 0, 0, 0, 0, 0, 0, 0, 0)
        assertSystemTime(rule.stDaylightDate, 0, 0, 0, 0, 0, 0, 0, 0)
    }

    /// [MS-OXOCAL] 4.1.5 PidLidTimeZoneStruct
    func testTimeZoneStruct() throws {
        let data = bytes("""
        E001000000000000C4FFFFFF000000000B00000001000200000000000000000000000300000002000200000000000
        000
        """)
        XCTAssertEqual(48, data.count)
        var dataStream = DataStream(data)
        let timeZone = try TimeZoneStruct(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual(480, timeZone.lBias)
        XCTAssertEqual(0, timeZone.lStandardBias)
        XCTAssertEqual(-60, timeZone.lDaylightBias)
        XCTAssertEqual(0, timeZone.wStandardYear)
        assertSystemTime(timeZone.stStandardDate, 0, 11, 0, 1, 2, 0, 0, 0)
        XCTAssertEqual(0, timeZone.wDaylightYear)
        assertSystemTime(timeZone.stDaylightDate, 0, 3, 0, 2, 2, 0, 0, 0)
    }

    // MARK: - [MS-OXOCAL] 2.2.12.5 PidTagScheduleInfoAppointmentTombstone

    private func tombstone(globalObjectIdSize: String, globalObjectId: String) -> [UInt8] {
        return bytes("CDAFDEBE 14000000 03000000 01000000 14000000"
                     + "3499BC0C 5299BC0C" + globalObjectIdSize + globalObjectId
                     + "0400 54657374")
    }

    func testScheduleInfoAppointmentTombstone() throws {
        var dataStream = DataStream(tombstone(globalObjectIdSize: "38000000", globalObjectId: globalObjectIdHex))
        let tombstone = try ScheduleInfoAppointmentTombstone(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual(0xBEDEAFCD, tombstone.identifier)
        XCTAssertEqual(0x14, tombstone.headerSize)
        XCTAssertEqual(3, tombstone.version)
        XCTAssertEqual(1, tombstone.recordsCount)
        XCTAssertEqual(0x14, tombstone.recordsSize)
        XCTAssertEqual(1, tombstone.records.count)

        let record = tombstone.records[0]
        XCTAssertEqual(utc(2007, 4, 16, 11, 0), record.startTime)
        XCTAssertEqual(utc(2007, 4, 16, 11, 30), record.endTime)
        XCTAssertEqual(56, record.globalObjectIdSize)
        XCTAssertEqual(globalObjectIdByteArrayID, record.globalObjectId.byteArrayID)
        XCTAssertEqual(2008, record.globalObjectId.year)
        XCTAssertEqual(3, record.globalObjectId.m)
        XCTAssertEqual(25, record.globalObjectId.d)
        XCTAssertEqual(utc(2008, 2, 20, 17, 16, 51).addingTimeInterval(0.109).timeIntervalSinceReferenceDate, record.globalObjectId.creationTime.timeIntervalSinceReferenceDate, accuracy: 1e-6)
        XCTAssertEqual(0, record.globalObjectId.x)
        XCTAssertEqual(16, record.globalObjectId.size)
        XCTAssertEqual(globalObjectIdData, record.globalObjectId.data)
        XCTAssertEqual(4, record.usernameSize)
        XCTAssertEqual("Test", record.username)
    }

    func testRecordGlobalObjectIdSizeMustMatch() {
        // GlobalObjectIdSize 60 for a 56-byte GlobalObjectId followed by 4 spare bytes.
        var dataStream = DataStream(tombstone(globalObjectIdSize: "3C000000", globalObjectId: globalObjectIdHex + "00000000"))
        XCTAssertThrowsError(try ScheduleInfoAppointmentTombstone(dataStream: &dataStream))

        // GlobalObjectIdSize 52: too small for the GlobalObjectId.
        dataStream = DataStream(tombstone(globalObjectIdSize: "34000000", globalObjectId: globalObjectIdHex))
        XCTAssertThrowsError(try ScheduleInfoAppointmentTombstone(dataStream: &dataStream))
    }

    // MARK: - [MS-OXCMSG] 2.2.1.60.4 PidTagStartDateEtc

    func testStartDateEtc() throws {
        // A 4-byte default retention period then an 8-byte FILETIME, as written by Outlook.
        var dataStream = DataStream(bytes("1E000000 D615D6C4B3A4D601"))
        let startDateEtc = try StartDateEtc(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual(30, startDateEtc.defaultRetentionPeriod)
        // The FILETIME is 132474331062474198: 46.2474198 seconds.
        XCTAssertEqual(utc(2020, 10, 17, 18, 31, 46).addingTimeInterval(0.2474198).timeIntervalSinceReferenceDate, startDateEtc.startDate.timeIntervalSinceReferenceDate, accuracy: 1e-6)
    }

    static var allTests = [
        ("testWeeklyRecurrenceWithoutExceptions", testWeeklyRecurrenceWithoutExceptions),
        ("testWeeklyRecurrenceWithExceptions", testWeeklyRecurrenceWithExceptions),
        ("testWriterVersion2_3008HasNoChangeHighlight", testWriterVersion2_3008HasNoChangeHighlight),
        ("testDailyRecurrenceWithDeletedInstances", testDailyRecurrenceWithDeletedInstances),
        ("testMonthNthRecurrenceWithExceptions", testMonthNthRecurrenceWithExceptions),
        ("testYearlyRecurrenceWithExceptions", testYearlyRecurrenceWithExceptions),
        ("testYearlyHebrewLunarRecurrenceWithExceptions", testYearlyHebrewLunarRecurrenceWithExceptions),
        ("testExceptionCountMustMatchModifiedInstanceCount", testExceptionCountMustMatchModifiedInstanceCount),
        ("testMonthPatternTypes", testMonthPatternTypes),
        ("testHjMonthNthWeekdays", testHjMonthNthWeekdays),
        ("testStandaloneRecurrencePatternWithSlidingFlag", testStandaloneRecurrencePatternWithSlidingFlag),
        ("testDayOfWeekBits", testDayOfWeekBits),
        ("testInvalidRecurrencePatternValuesThrow", testInvalidRecurrencePatternValuesThrow),
        ("testExceptionInfoWithEveryOverride", testExceptionInfoWithEveryOverride),
        ("testExceptionInfoEmptySubjectUsesSubjectLength2", testExceptionInfoEmptySubjectUsesSubjectLength2),
        ("testChangeHighlightWithReservedBytes", testChangeHighlightWithReservedBytes),
        ("testChangeHighlightSizeSmallerThanValueThrows", testChangeHighlightSizeSmallerThanValueThrows),
        ("testExtendedExceptionSubjectOnlyWithReservedBlockEE2", testExtendedExceptionSubjectOnlyWithReservedBlockEE2),
        ("testExtendedExceptionReservedBlockEE1MustBeEmpty", testExtendedExceptionReservedBlockEE1MustBeEmpty),
        ("testGlobalObjectId", testGlobalObjectId),
        ("testCleanGlobalObjectId", testCleanGlobalObjectId),
        ("testGlobalObjectIdReservedXMustBeZero", testGlobalObjectIdReservedXMustBeZero),
        ("testAppointmentTimeZoneDefinition", testAppointmentTimeZoneDefinition),
        ("testTZRuleFlagBits", testTZRuleFlagBits),
        ("testTimeZoneStruct", testTimeZoneStruct),
        ("testScheduleInfoAppointmentTombstone", testScheduleInfoAppointmentTombstone),
        ("testRecordGlobalObjectIdSizeMustMatch", testRecordGlobalObjectIdSizeMustMatch),
        ("testStartDateEtc", testStartDateEtc),
    ]
}
