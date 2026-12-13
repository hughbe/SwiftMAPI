//
//  FreeBusyEntryIds.swift
//  
//
//  Created by Hugh Bellamy on 30/10/2020.
//

import DataStream
import Foundation

public struct FreeBusyEntryIds: Sendable {
    public let firstValue: Data
    public let delegateInformationEntryId: EntryID?
    public let freeBusyMessageEntryId: EntryID?
    public let freeBusyDataEntryId: EntryID?
    public let remainingData: [Data]
    
    public init(data: [Data]) throws {
        func getEntryId(index: Int) throws -> EntryID? {
            // A shorter array means the later folders don't exist.
            guard index < data.count else {
                return nil
            }

            var dataStream = DataStream(data[index])
            if dataStream.count == 0 {
                return nil
            }
             
            return try getEntryID(dataStream: &dataStream, size: dataStream.count)
        }
        
        self.firstValue = data.first ?? Data()
        self.delegateInformationEntryId = try getEntryId(index: 1)
        self.freeBusyMessageEntryId = try getEntryId(index: 2)
        self.freeBusyDataEntryId = try getEntryId(index: 3)
        self.remainingData = [Data](data.dropFirst(4))
    }
}
