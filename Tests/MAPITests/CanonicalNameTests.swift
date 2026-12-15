//
//  CanonicalNameTests.swift
//
//
//  Created by Hugh Bellamy on 15/12/2026.
//

@testable import MAPI
import XCTest

final class CanonicalNameTests: XCTestCase {
    func testPropertyIds() {
        XCTAssertEqual("PidTagSubject", PropertyId.tagSubject.canonicalName)
        XCTAssertEqual("PidTagMessageFlags", PropertyId.tagMessageFlags.canonicalName)
        // An ID with two names is called by the one [MS-OXPROPS] defines.
        XCTAssertEqual("PidTagTemplateData", PropertyId.tagTemplateDataOrTagAcknowledgementMode.canonicalName)
        // Properties [MS-OXPROPS] doesn't define have no canonical name.
        XCTAssertNil(PropertyId.PR_SECURITY.canonicalName)
        XCTAssertNil(PropertyId.unknown0x0000.canonicalName)
    }

    func testNamedProperties() {
        XCTAssertEqual("PidLidAppointmentRecur", NamedProperty.lidAppointmentRecur.canonicalName)
        XCTAssertEqual("PidNameKeywords", NamedProperty.nameKeywords.canonicalName)
        XCTAssertEqual("PidLidAddressBookProviderArrayType", NamedProperty(set: .address, lid: 0x00008029).canonicalName)
        XCTAssertNil(NamedProperty(set: .address, lid: 0x0000FFFF).canonicalName)
        XCTAssertNil(NamedProperty.inTransitMessageCorrelator.canonicalName)
        // Named properties from the Outlook MAPI reference, rather than [MS-OXPROPS].
        XCTAssertEqual("PidLidRemoteEntryId", NamedProperty.lidRemoteEntryId.canonicalName)
        // [MS-OXPROPS] gives "urn:schemas:calendar:locationurl" two names, PidNameCalendarLocationUrl and PidNameLocationUrl:
        // the first is used, so 513 documented properties have 512 entries.
        XCTAssertEqual(512, NamedProperty.canonicalNames.count)
        XCTAssertEqual("PidNameCalendarLocationUrl", NamedProperty.nameLocationUrl.canonicalName)
    }

    func testEveryNameLooksLikeOne() {
        for (property, name) in NamedProperty.canonicalNames {
            XCTAssertTrue(name.hasPrefix("PidLid") || name.hasPrefix("PidName"), "\(property): \(name)")
        }
    }
}
