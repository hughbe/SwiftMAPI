//
//  PropertyNameTests.swift
//
//
//  Created by Hugh Bellamy on 12/12/2026.
//

@testable import MAPI
import XCTest

final class PropertyNameTests: XCTestCase {
    /// [MS-PST] 2.4.7: the name-to-ID map's property IDs are ordinary properties outside the map.
    func testNameToIdMapIdsUseTheirMapiNames() {
        let described = propertiesString(properties: [
            0x0001: UInt32(1), 0x0002: true, 0x1000: "Body text", 0x1005: Data([1]), 0x67FF: UInt32(0)
        ], namedProperties: nil)
        XCTAssertTrue(described.contains("- tagBody: \"Body text\""), described)
        XCTAssertTrue(described.contains("- tagAlternateRecipientAllowed: true"), described)
        XCTAssertTrue(described.contains("- tagTemplateDataOrTagAcknowledgementMode: "), described)
        XCTAssertFalse(described.contains("tagNameidBucketBase"), described)
        XCTAssertFalse(described.contains("tagNameidStreamGuid"), described)
        // IDs only PST names: still named.
        XCTAssertTrue(described.contains("- tagNameidBucket0x1005: "), described)
        XCTAssertTrue(described.contains("- tagPstPassword: "), described)
    }
}
