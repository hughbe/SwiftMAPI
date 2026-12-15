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

        return Data(EntryIDFixtures.concat(le32(body.count + 12), le32(body.count), Array("MELA".utf8), le32(0), body))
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
        // Code pages Foundation can't decode on Linux decode the same way there too.
        XCTAssertEqual("<p>\u{439}</p>", MockStorage(properties: [
            PropertyId.tagBodyHtml.rawValue: Data([0x3C, 0x70, 0x3E, 0xCA, 0x3C, 0x2F, 0x70, 0x3E]),
            PropertyId.tagInternetCodepage.rawValue: Int32(20866),
        ]).htmlBody)
        XCTAssertEqual("<p>\u{4E2D}\u{6587}</p>", MockStorage(properties: [
            PropertyId.tagBodyHtml.rawValue: Data([0x3C, 0x70, 0x3E, 0xD6, 0xD0, 0xCE, 0xC4, 0x3C, 0x2F, 0x70, 0x3E]),
            PropertyId.tagInternetCodepage.rawValue: Int32(936),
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

    // MARK: - textBody

    func testTextBody() {
        // PidTagBody first.
        XCTAssertEqual("stored", MockStorage(properties: [
            PropertyId.tagBody.rawValue: "stored",
            PropertyId.tagRtfCompressed.rawValue: uncompressed("{\\rtf1\\ansi\\fromtext \\deff0 from rtf}"),
        ]).textBody)
        // Or else the plain text the RTF body was made from.
        XCTAssertEqual("from rtf\r\nline", MockStorage(properties: [
            PropertyId.tagRtfCompressed.rawValue: uncompressed("{\\rtf1\\ansi\\fromtext \\deff0 from rtf\\par line}"),
        ]).textBody)
        // HTML and RTF aren't converted to text.
        XCTAssertNil(MockStorage(properties: [PropertyId.tagRtfCompressed.rawValue: BodyTests.compressedHtmlRtf]).textBody)
        XCTAssertNil(MockStorage(properties: [PropertyId.tagRtfCompressed.rawValue: uncompressed("{\\rtf1\\ansi hi}")]).textBody)
        XCTAssertNil(MockStorage(properties: [:]).textBody)
    }

    // MARK: - [MS-OXBBODY] 2.1.3.1 Best Body Algorithm

    private func storage(plain: Bool = false, rtf: Data? = nil, html: Bool = false, rtfInSync: Bool? = nil,
                         nativeBody: Int32? = nil, messageClass: String? = nil) -> MockStorage {
        var properties: [UInt16: Any] = [:]
        if plain {
            properties[PropertyId.tagBody.rawValue] = "plain"
        }
        if let rtf = rtf {
            properties[PropertyId.tagRtfCompressed.rawValue] = rtf
        }
        if html {
            properties[PropertyId.tagBodyHtml.rawValue] = Data("<p>html</p>".utf8)
        }
        if let rtfInSync = rtfInSync {
            properties[PropertyId.tagRtfInSync.rawValue] = rtfInSync
        }
        if let nativeBody = nativeBody {
            properties[PropertyId.tagNativeBody.rawValue] = nativeBody
        }
        if let messageClass = messageClass {
            properties[PropertyId.tagMessageClass.rawValue] = messageClass
        }
        return MockStorage(properties: properties)
    }

    private var plainRtf: Data { uncompressed("{\\rtf1\\ansi\\deff0 {\\b rtf}}") }

    func testBestBodyTable() {
        // 1: no body.
        XCTAssertNil(storage().bestBodyFormat)
        XCTAssertNil(storage(rtfInSync: true).bestBody)
        // 6 and 7: RTF and HTML, by PidTagRtfInSync, with or without plain text.
        XCTAssertEqual(.rtf, storage(rtf: plainRtf, html: true, rtfInSync: true).bestBodyFormat)
        XCTAssertEqual(.rtf, storage(plain: true, rtf: plainRtf, html: true, rtfInSync: true).bestBodyFormat)
        XCTAssertEqual(.html, storage(rtf: plainRtf, html: true, rtfInSync: false).bestBodyFormat)
        XCTAssertEqual(.html, storage(plain: true, rtf: plainRtf, html: true).bestBodyFormat)
        // 8 and 9.1: plain text and RTF, by PidTagRtfInSync, which is FALSE if missing.
        XCTAssertEqual(.rtf, storage(plain: true, rtf: plainRtf, rtfInSync: true).bestBodyFormat)
        XCTAssertEqual(.plainText, storage(plain: true, rtf: plainRtf, rtfInSync: false).bestBodyFormat)
        XCTAssertEqual(.plainText, storage(plain: true, rtf: plainRtf).bestBodyFormat)
        // 9.2, 9.3 and 9.4: one format.
        XCTAssertEqual(.rtf, storage(rtf: plainRtf).bestBodyFormat)
        XCTAssertEqual(.plainText, storage(plain: true, rtfInSync: true).bestBodyFormat)
        XCTAssertEqual(.html, storage(html: true).bestBodyFormat)
        // 10 would make plain text and HTML without RTF plain text. Outlook stores HTML messages in PST files this way.
        XCTAssertEqual(.html, storage(plain: true, html: true).bestBodyFormat)
        XCTAssertEqual(.html, storage(plain: true, html: true, rtfInSync: true).bestBodyFormat)
        // RTF that encapsulates HTML is HTML a server would give as PidTagHtml, so with plain text and PidTagRtfInSync FALSE
        // it is 7, not 9.1. Outlook stores HTML messages in PST files this way too.
        XCTAssertEqual(.html, storage(plain: true, rtf: BodyTests.compressedHtmlRtf, rtfInSync: false).bestBodyFormat)
        XCTAssertEqual(.html, storage(plain: true, rtf: BodyTests.compressedHtmlRtf).bestBodyFormat)
        XCTAssertEqual(.rtf, storage(plain: true, rtf: BodyTests.compressedHtmlRtf, rtfInSync: true).bestBodyFormat)
        XCTAssertEqual(.html("<div dir=\"auto\">Just a test to get an email with one cc recipient.</div>\r\n"),
                       storage(plain: true, rtf: BodyTests.compressedHtmlRtf).bestBody)
        // RTF made from plain text isn't HTML: 9.1 stands.
        XCTAssertEqual(.plainText, storage(plain: true, rtf: uncompressed("{\\rtf1\\ansi\\fromtext \\deff0 hi}")).bestBodyFormat)
    }

    func testNativeBodyNamesTheBestBody() {
        // Step 1: PidTagNativeBody 1, 2 or 3 is used as it is.
        XCTAssertEqual(.plainText, storage(rtf: plainRtf, html: true, nativeBody: 1).bestBodyFormat)
        XCTAssertEqual(.rtf, storage(plain: true, html: true, nativeBody: 2).bestBodyFormat)
        XCTAssertEqual(.html, storage(plain: true, rtf: plainRtf, rtfInSync: true, nativeBody: 3).bestBodyFormat)
        // Other values, and values MS-OXCMSG doesn't define, go on to the table.
        XCTAssertEqual(.rtf, storage(plain: true, rtf: plainRtf, rtfInSync: true, nativeBody: 0).bestBodyFormat)
        XCTAssertEqual(.rtf, storage(plain: true, rtf: plainRtf, rtfInSync: true, nativeBody: 4).bestBodyFormat)
        XCTAssertEqual(.rtf, storage(plain: true, rtf: plainRtf, rtfInSync: true, nativeBody: 99).bestBodyFormat)
    }

    func testSmimeMessagesAreUndefined() {
        // 2.1.3.3 Undefined for "IPM.Note.SMIME", in any case, but not for a clear-signed message.
        XCTAssertNil(storage(plain: true, messageClass: "IPM.Note.SMIME").bestBodyFormat)
        XCTAssertNil(storage(plain: true, messageClass: "ipm.note.smime").bestBody)
        XCTAssertEqual(.plainText, storage(plain: true, messageClass: "IPM.Note.SMIME.MultipartSigned").bestBodyFormat)
        XCTAssertEqual(.plainText, storage(plain: true, messageClass: "IPM.Note").bestBodyFormat)
    }

    func testBestBodyReadsWhatRtfWasMadeFrom() {
        // 2.1.3.2 RTF made from HTML is that HTML.
        XCTAssertEqual(.html("<div dir=\"auto\">Just a test to get an email with one cc recipient.</div>\r\n"),
                       storage(rtf: BodyTests.compressedHtmlRtf).bestBody)
        // RTF made from plain text is that text.
        XCTAssertEqual(.text("hi"), storage(rtf: uncompressed("{\\rtf1\\ansi\\fromtext \\deff0 hi}")).bestBody)
        // Other RTF is RTF.
        XCTAssertEqual(.rtf(Data("{\\rtf1\\ansi\\deff0 {\\b rtf}}".utf8)), storage(rtf: plainRtf).bestBody)
        // HTML and plain text are htmlBody and PidTagBody.
        XCTAssertEqual(.html("<p>html</p>"), storage(plain: true, html: true).bestBody)
        XCTAssertEqual(.text("plain"), storage(plain: true, rtf: plainRtf).bestBody)
    }

    func testBestBodyFallsBackWhenTheBestCantBeRead() {
        let damaged = Data([1, 2, 3])
        // Damaged RTF: HTML, then plain text.
        XCTAssertEqual(.html("<p>html</p>"), storage(plain: true, rtf: damaged, html: true, rtfInSync: true).bestBody)
        XCTAssertEqual(.text("plain"), storage(plain: true, rtf: damaged, rtfInSync: true).bestBody)
        XCTAssertNil(storage(rtf: damaged).bestBody)
        // PidTagNativeBody names a body the message doesn't store.
        XCTAssertEqual(.text("plain"), storage(plain: true, nativeBody: 3).bestBody)
        XCTAssertEqual(.html("<p>html</p>"), storage(html: true, nativeBody: 1).bestBody)
        XCTAssertEqual(.rtf(Data("{\\rtf1\\ansi\\deff0 {\\b rtf}}".utf8)), storage(rtf: plainRtf, nativeBody: 1).bestBody)
    }
}
