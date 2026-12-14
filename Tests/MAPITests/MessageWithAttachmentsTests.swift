//
//  MessageWithAttachmentsTests.swift
//
//
//  Created by Hugh Bellamy on 14/12/2026.
//

import Foundation
@testable import MAPI
import MimeReader
import XCTest

/// `attachment(contentId:)`, `attachment(url:baseURL:)` and `security`, which MsgReader and PstReader share. MsgReader's
/// tests check them on real .msg files too.
final class MessageWithAttachmentsTests: XCTestCase {
    private struct MockStorage: MessageStorage {
        var properties: [PropertyId: Any]

        func getProperty<T>(id: UInt16) -> T? {
            return PropertyId(rawValue: id).flatMap { properties[$0] } as? T
        }

        func getProperty<T>(name: NamedProperty) -> T? {
            return nil
        }
    }

    private struct MockMessage: MessageWithAttachments {
        var properties: [PropertyId: Any] = [:]
        var readableAttachments: [MockStorage]

        func getProperty<T>(id: UInt16) -> T? {
            return PropertyId(rawValue: id).flatMap { properties[$0] } as? T
        }

        func getProperty<T>(name: NamedProperty) -> T? {
            return nil
        }
    }

    private func attachment(_ name: String, _ properties: [PropertyId: Any] = [:]) -> MockStorage {
        var properties = properties
        properties[.tagAttachLongFilename] = name
        return MockStorage(properties: properties)
    }

    func testAttachmentByContentId() {
        let message = MockMessage(readableAttachments: [
            attachment("a.png", [.tagAttachContentId: "image001.png@01D66282.5CC91E40"]),
            attachment("b.png", [.tagAttachContentId: "<Image 2@example.com>"]),
            attachment("c.png", [.tagAttachContentId: "IMAGE003.PNG"]),
            attachment("d.png", [.tagAttachContentId: "image003.png"]),
            attachment("no-id.txt"),
        ])

        XCTAssertEqual("a.png", message.attachment(contentId: "cid:image001.png@01D66282.5CC91E40")?.attachLongFilename)
        XCTAssertEqual("a.png", message.attachment(contentId: "image001.png@01D66282.5CC91E40")?.attachLongFilename)
        XCTAssertEqual("a.png", message.attachment(contentId: "<image001.png@01D66282.5CC91E40>")?.attachLongFilename)
        XCTAssertEqual("a.png", message.attachment(contentId: "CID:IMAGE001.PNG@01d66282.5cc91e40")?.attachLongFilename)
        // A "cid:" URL's %-escapes are decoded; a stored Content-ID's angle brackets are removed.
        XCTAssertEqual("b.png", message.attachment(contentId: "cid:Image%202@example.com")?.attachLongFilename)
        // An exact match wins over one that differs in case.
        XCTAssertEqual("d.png", message.attachment(contentId: "cid:image003.png")?.attachLongFilename)
        XCTAssertEqual("c.png", message.attachment(contentId: "cid:IMAGE003.PNG")?.attachLongFilename)
        XCTAssertNil(message.attachment(contentId: "cid:missing@example.com"))
        XCTAssertNil(message.attachment(contentId: ""))
        XCTAssertNil(message.attachment(contentId: "cid:"))
    }

    func testPercentEscapesInCidUrl() {
        XCTAssertEqual("a b@c", ContentId.normalize("cid:a%20b@c", isURL: nil))
        XCTAssertEqual("a%20b@c", ContentId.normalize("<a%20b@c>", isURL: false))
        XCTAssertEqual("a%zz@c", ContentId.normalize("cid:a%zz@c", isURL: nil))
        XCTAssertEqual("x@y", ContentId.normalize("  <x@y> ", isURL: nil))
    }

    func testAttachmentByUrl() {
        let message = MockMessage(properties: [.tagBodyContentLocation: "http://example.com/mail/"], readableAttachments: [
            attachment("1.jpg", [.tagAttachContentLocation: "1.jpg"]),
            attachment("2.jpg", [.tagAttachContentLocation: "images/2.jpg", .tagAttachContentBase: "http://example.com/"]),
            attachment("3.jpg", [.tagAttachContentLocation: "http://other.example/3.jpg"]),
            attachment("cid.png", [.tagAttachContentId: "cid-image"]),
        ])

        // Relative URLs are resolved against the message's PidTagBodyContentLocation, and each attachment's
        // PidTagAttachContentBase.
        XCTAssertEqual("1.jpg", message.attachment(url: "1.jpg")?.attachLongFilename)
        XCTAssertEqual("1.jpg", message.attachment(url: "./1.jpg")?.attachLongFilename)
        XCTAssertEqual("1.jpg", message.attachment(url: "http://example.com/mail/1.jpg")?.attachLongFilename)
        XCTAssertEqual("2.jpg", message.attachment(url: "http://example.com/images/2.jpg")?.attachLongFilename)
        XCTAssertEqual("2.jpg", message.attachment(url: "../images/2.jpg")?.attachLongFilename)
        XCTAssertEqual("3.jpg", message.attachment(url: "HTTP://OTHER.EXAMPLE/3.JPG")?.attachLongFilename)
        XCTAssertEqual("cid.png", message.attachment(url: " cid:cid-image")?.attachLongFilename)
        XCTAssertNil(message.attachment(url: "1.jpg", baseURL: "http://elsewhere.example/"))
        XCTAssertNil(message.attachment(url: "4.jpg"))

        // Without a PidTagBodyContentLocation, both default to "thismessage:/".
        let plain = MockMessage(readableAttachments: [attachment("1.jpg", [.tagAttachContentLocation: "1.jpg"])])
        XCTAssertEqual("1.jpg", plain.attachment(url: "thismessage:/1.jpg")?.attachLongFilename)
    }

    func testSecurity() throws {
        let signed = Data("""
            Content-Type: multipart/signed; protocol="application/pkcs7-signature"; micalg=sha-256; boundary="b"\r
            \r
            --b\r
            Content-Type: text/plain\r
            \r
            Signed text\r
            --b\r
            Content-Type: application/pkcs7-signature; name="smime.p7s"\r
            Content-Transfer-Encoding: base64\r
            \r
            AAAA\r
            --b--\r

            """.utf8)
        let clearSigned = MockMessage(properties: [.tagMessageClass: "IPM.Note.SMIME.MultipartSigned"], readableAttachments: [
            attachment("smime.p7m", [.tagAttachMimeTag: "multipart/signed", .tagAttachDataBinary: signed]),
        ])
        guard case let .clearSigned(entity)? = clearSigned.security else {
            return XCTFail("Expected a clear-signed message, got \(String(describing: clearSigned.security))")
        }
        XCTAssertEqual("multipart/signed", entity.contentType.mimeType)
        XCTAssertEqual(2, entity.parts.count)

        // An S/MIME attachment that isn't CMS data.
        let garbage = Data([0x01, 0x02, 0x03])
        let unknown = MockMessage(properties: [.tagMessageClass: "IPM.Note.SMIME"], readableAttachments: [
            attachment("smime.p7m", [.tagAttachDataBinary: garbage]),
        ])
        guard case let .unknown(data)? = unknown.security else {
            return XCTFail("Expected unknown data, got \(String(describing: unknown.security))")
        }
        XCTAssertEqual(garbage, data)

        // Only an S/MIME message class is read.
        let note = MockMessage(properties: [.tagMessageClass: "IPM.Note"], readableAttachments: clearSigned.readableAttachments)
        XCTAssertNil(note.security)
        // An S/MIME message without its attachment.
        XCTAssertNil(MockMessage(properties: [.tagMessageClass: "IPM.Note.SMIME"], readableAttachments: []).security)
    }
}
