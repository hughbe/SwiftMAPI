//
//  Date+InitMinutesSince1601.swift
//  
//
//  Created by Hugh Bellamy on 26/10/2020.
//

import Foundation

public extension Date {
    /// A date stored as minutes since 1601-01-01 00:00 UTC, as in recurrence patterns
    /// ([MS-OXOCAL] 2.2.1.44.1) and free/busy data.
    init(minutesSince1601: UInt32) {
        // 1601-01-01 is 11,644,473,600 seconds before 1970-01-01.
        let secondsFrom1601To1970: Int64 = 11_644_473_600
        self = Date(timeIntervalSince1970: TimeInterval(Int64(minutesSince1601) * 60 - secondsFrom1601To1970))
    }
}
