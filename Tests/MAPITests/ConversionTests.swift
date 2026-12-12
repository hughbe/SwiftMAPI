import Foundation
import XCTest
@testable import MAPI

final class ConversionTests: XCTestCase {
    private func utc(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0, _ second: Int = 0) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: second))!
    }

    func testMinutesSince1601() {
        XCTAssertEqual(utc(1601, 1, 1), Date(minutesSince1601: 0))
        XCTAssertEqual(utc(2000, 1, 1), Date(minutesSince1601: 209_852_640))
        XCTAssertEqual(utc(2000, 1, 1, 0, 1), Date(minutesSince1601: 209_852_641))
        // The largest value, in 9767.
        XCTAssertEqual(utc(1601, 1, 1).addingTimeInterval(Double(UInt32.max) * 60), Date(minutesSince1601: .max))
    }

    func testFloatingTime() {
        XCTAssertEqual(utc(1899, 12, 30), Date(floatingTime: 0))
        XCTAssertEqual(utc(1899, 12, 31), Date(floatingTime: 1))
        XCTAssertEqual(utc(1900, 1, 1, 12), Date(floatingTime: 2.5))
        XCTAssertEqual(utc(2000, 1, 1), Date(floatingTime: 36_526))
        XCTAssertEqual(utc(2023, 3, 15, 18), Date(floatingTime: 45_000.75))
        // Before the epoch the fraction still counts forwards from midnight.
        XCTAssertEqual(utc(1899, 12, 29, 6), Date(floatingTime: -1.25))
        XCTAssertEqual(utc(1899, 12, 30, 6), Date(floatingTime: -0.25))
        XCTAssertEqual(utc(9999, 12, 31), Date(floatingTime: 2_958_465))
        // Foundation's calendar is Julian before 1582, so count days from the epoch instead.
        XCTAssertEqual(utc(1899, 12, 30).addingTimeInterval(-657_434 * 86_400), Date(floatingTime: -657_434))

        XCTAssertNil(Date(floatingTime: 2_958_466))
        XCTAssertNil(Date(floatingTime: -657_435))
        XCTAssertNil(Date(floatingTime: .nan))
        XCTAssertNil(Date(floatingTime: .infinity))
    }

    func testCurrency() {
        XCTAssertEqual(0, Double(currency: 0))
        XCTAssertEqual(1.2345, Double(currency: 12_345))
        XCTAssertEqual(-1.2345, Double(currency: -12_345))
        XCTAssertEqual(-0.0001, Double(currency: Int64(bitPattern: 0xFFFF_FFFF_FFFF_FFFF)))
        XCTAssertEqual(Double(Int64.max) / 10_000, Double(currency: .max))
    }

    static var allTests = [
        ("testMinutesSince1601", testMinutesSince1601),
        ("testFloatingTime", testFloatingTime),
        ("testCurrency", testCurrency),
    ]
}
