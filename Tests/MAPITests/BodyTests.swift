//
//  BodyTests.swift
//
//
//  Created by Hugh Bellamy on 13/12/2026.
//

import CompressedRtf
import Foundation
import MAPI
import XCTest

final class BodyTests: XCTestCase {
    private struct MockStorage: MessageStorage {
        var properties: [UInt16: Any]

        func getProperty<T>(id: UInt16) -> T? {
            return properties[id] as? T
        }

        func getProperty<T>(name: NamedProperty) -> T? {
            return nil
        }
    }

    /// PidTagRtfCompressed of an HTML message that Outlook stored only as RTF.
    private static let compressedHtmlRtf = Data(base64Encoded:
        "FQEAAPoBAABMWkZ17crQCgMACgByY3BnMTI1gjIDQ2h0bWwxAzH4YmlkBAADMAEDAfcKgP8CpAPkBxMCgBCDAFAEVghVnweyEbUO" +
        "UQMBAgBjaArAcHNldDIGAAbDEbUzewRGFEcwErwRwwjvCfc72xivDjA1EbIMYGMAUAsJmQFkMzYW4AulNCAQggwqXA6yAZBnOTYg" +
        "EjwPUHYgD1ByPSKAYXV0byI+fR3TPQAhIAAAH6UW4B2pNjQjH48gkkp1cwVAYSDOdAeQBUAfQCBnFLAjMB0DoGUAwAMRA/B0aCBB" +
        "AiBlIGNjIBiwY/cFIAiQAjAuHakBwCGnCqInIacKcR2LMTAdYDwv/x6RH3knuB18HNEKshfALJA=")!

    /// [MS-OXRTFCP] 2.2.1.1: an uncompressed RTF body, which has "MELA" for its COMPTYPE and no CRC.
    private func uncompressed(_ rtf: String) -> Data {
        let body = Array(rtf.utf8)
        func le32(_ value: Int) -> [UInt8] {
            return [UInt8(value & 0xFF), UInt8((value >> 8) & 0xFF), UInt8((value >> 16) & 0xFF), UInt8(value >> 24)]
        }

        return Data(le32(body.count + 12) + le32(body.count) + Array("MELA".utf8) + le32(0) + body)
    }

    func testHtmlFromRtf() {
        let storage = MockStorage(properties: [PropertyId.tagRtfCompressed.rawValue: BodyTests.compressedHtmlRtf])
        XCTAssertNil(storage.bodyHtml)
        XCTAssertEqual(.html, storage.rtfEncapsulation)
        XCTAssertEqual("<div dir=\"auto\">Just a test to get an email with one cc recipient.</div>\r\n", storage.htmlBody)
        XCTAssertTrue(storage.rtfBody.map { String(decoding: $0, as: UTF8.self) }?.hasPrefix("{\\rtf1\\ansi\\ansicpg1252\\fromhtml1") ?? false)
    }

    func testStoredHtmlComesFirst() {
        // PidTagBodyHtml as text, as MsgReader returns a PtypString.
        let storage = MockStorage(properties: [
            PropertyId.tagBodyHtml.rawValue: "<p>stored</p>",
            PropertyId.tagRtfCompressed.rawValue: BodyTests.compressedHtmlRtf,
        ])
        XCTAssertEqual("<p>stored</p>", storage.htmlBody)
    }

    func testStoredHtmlBytesUseTheInternetCodePage() {
        let bytes = Data([0x3C, 0x70, 0x3E, 0xE9, 0x3C, 0x2F, 0x70, 0x3E])
        XCTAssertEqual("<p>\u{E9}</p>", MockStorage(properties: [
            PropertyId.tagBodyHtml.rawValue: bytes,
            PropertyId.tagInternetCodepage.rawValue: Int32(28591),
        ]).htmlBody)
        XCTAssertEqual("<p>\u{439}</p>", MockStorage(properties: [
            PropertyId.tagBodyHtml.rawValue: bytes,
            PropertyId.tagInternetCodepage.rawValue: Int32(1251),
        ]).htmlBody)
        XCTAssertEqual("<p>\u{E9}</p>", MockStorage(properties: [
            PropertyId.tagBodyHtml.rawValue: Data("<p>\u{E9}</p>".utf8),
            PropertyId.tagInternetCodepage.rawValue: Int32(65001),
        ]).htmlBody)
        // With no code page, UTF-8 if the bytes are valid in it, and Windows-1252 otherwise.
        XCTAssertEqual("<p>\u{E9}</p>", MockStorage(properties: [PropertyId.tagBodyHtml.rawValue: Data("<p>\u{E9}</p>".utf8)]).htmlBody)
        XCTAssertEqual("<p>\u{E9}</p>", MockStorage(properties: [PropertyId.tagBodyHtml.rawValue: bytes]).htmlBody)
    }

    func testTextAndPlainRtf() {
        let text = MockStorage(properties: [PropertyId.tagRtfCompressed.rawValue: uncompressed("{\\rtf1\\ansi\\fromtext \\deff0 hi}")])
        XCTAssertEqual(.text, text.rtfEncapsulation)
        XCTAssertNil(text.htmlBody)
        XCTAssertEqual("{\\rtf1\\ansi\\fromtext \\deff0 hi}", text.rtfBody.map { String(decoding: $0, as: UTF8.self) })

        let rtf = MockStorage(properties: [PropertyId.tagRtfCompressed.rawValue: uncompressed("{\\rtf1\\ansi hi}")])
        XCTAssertNil(rtf.rtfEncapsulation)
        XCTAssertNil(rtf.htmlBody)
        XCTAssertNotNil(rtf.rtfBody)
    }

    func testNoBodyOrDamagedRtf() {
        let empty = MockStorage(properties: [:])
        XCTAssertNil(empty.rtfBody)
        XCTAssertNil(empty.rtfEncapsulation)
        XCTAssertNil(empty.htmlBody)

        let damaged = MockStorage(properties: [PropertyId.tagRtfCompressed.rawValue: Data([1, 2, 3])])
        XCTAssertNil(damaged.rtfBody)
        XCTAssertNil(damaged.htmlBody)
    }
}
