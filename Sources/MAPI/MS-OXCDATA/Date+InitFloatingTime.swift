//
//  Date+InitFloatingTime.swift
//  
//
//  Created by Hugh Bellamy on 23/10/2020.
//

import Foundation

public extension Date {
    /// A PtypFloatingTime value ([MS-OXCDATA] 2.11.1): an OLE Automation date, counting days
    /// since 1899-12-30 00:00 with the time of day as the fraction. Before the epoch, the whole
    /// part counts days backwards but the fraction still counts forwards from midnight, so -1.25
    /// is 1899-12-29 06:00. Values outside the range OLE Automation allows give nil.
    init?(floatingTime: Double) {
        // The range .NET's DateTime.FromOADate accepts: years 100 to 9999.
        guard floatingTime.isFinite, floatingTime > -657_435.0, floatingTime < 2_958_466.0 else {
            return nil
        }

        let millisecondsPerDay: Int64 = 86_400_000
        var milliseconds = Int64(floatingTime * Double(millisecondsPerDay) + (floatingTime >= 0 ? 0.5 : -0.5))
        if milliseconds < 0 {
            // Make the time of day count forwards from midnight.
            milliseconds -= (milliseconds % millisecondsPerDay) * 2
        }

        // 1899-12-30 00:00 UTC is 2,209,161,600 seconds before 1970-01-01.
        let epochMilliseconds: Int64 = -2_209_161_600_000
        self = Date(timeIntervalSince1970: TimeInterval(epochMilliseconds + milliseconds) / 1000)
    }
}
