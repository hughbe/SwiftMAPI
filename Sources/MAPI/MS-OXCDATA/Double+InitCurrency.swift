//
//  File.swift
//  
//
//  Created by Hugh Bellamy on 23/10/2020.
//

public extension Double {
    /// A PtypCurrency value ([MS-OXCDATA] 2.11.1): a signed 64-bit integer scaled by 10,000.
    init(currency: Int64) {
        self = Double(currency) / 10_000
    }
}
