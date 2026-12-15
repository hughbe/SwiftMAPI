//
//  String8Tests.swift
//
//
//  Created by Hugh Bellamy on 15/12/2026.
//

import Foundation
import MAPI
import XCTest

final class String8Tests: XCTestCase {
    func testDecodesWithItsCodePage() {
        let value = String8(bytes: Data([0x50, 0xF8, 0xED, 0x6C, 0x69, 0x9A]), codePage: 1250)
        XCTAssertEqual("Příliš", value.string)
        XCTAssertEqual("Příliš", value.description)
        XCTAssertEqual(1250, value.codePage)
        XCTAssertEqual(Data([0x50, 0xF8, 0xED, 0x6C, 0x69, 0x9A]), value.bytes)
    }

    /// The bytes can be decoded again with another code page, when a file names the wrong one.
    func testDecodesWithAnotherCodePage() {
        let value = String8(bytes: Data([0xCF, 0xF0, 0xE8, 0xE2, 0xE5, 0xF2]), codePage: 1252)
        XCTAssertEqual("Ïðèâåò", value.string)
        XCTAssertEqual("Привет", value.string(codePage: 1251))
        XCTAssertNil(value.string(codePage: 42))
    }

    /// Bytes that aren't valid in the code page are read as UTF-8 if they are valid UTF-8, and as Windows-1252 otherwise.
    func testDecodesLeniently() {
        XCTAssertEqual("é", String8(bytes: Data([0xC3, 0xA9]), codePage: 20127).string)
        XCTAssertEqual("Aª", String8(bytes: Data([0x41, 0xAA]), codePage: 1253).string)
        XCTAssertEqual("é", String8(bytes: Data([0xE9]), codePage: 0).string)
    }

    /// A PtypString8 ends at its first NUL.
    func testEndsAtTheFirstNul() {
        let value = String8(bytes: Data([0x41, 0x42, 0x00, 0x43]), codePage: 1252)
        XCTAssertEqual("AB", value.string)
        XCTAssertEqual(Data([0x41, 0x42]), value.bytes)
        XCTAssertEqual("", String8(bytes: Data([0x00]), codePage: 1252).string)
    }

    func testSupportedCodePages() {
        XCTAssertEqual(1252, String8.defaultCodePage)
        XCTAssertTrue(String8.isSupported(codePage: 1252))
        XCTAssertTrue(String8.isSupported(codePage: 936))
        XCTAssertTrue(String8.isSupported(codePage: 65001))
        XCTAssertFalse(String8.isSupported(codePage: 1200))
        XCTAssertFalse(String8.isSupported(codePage: 1201))
        XCTAssertFalse(String8.isSupported(codePage: 12000))
        XCTAssertFalse(String8.isSupported(codePage: 12001))
        XCTAssertFalse(String8.isSupported(codePage: 0))
    }

    func testPtypString() {
        XCTAssertEqual("Hé", String(ptypString: Data([0x48, 0x00, 0xE9, 0x00])))
        XCTAssertEqual("H", String(ptypString: Data([0x48, 0x00, 0x00, 0x00, 0x49, 0x00])))
        XCTAssertEqual("H", String(ptypString: Data([0x48, 0x00, 0x49])))
        XCTAssertEqual("\u{FFFD}", String(ptypString: Data([0x00, 0xD8])))
        XCTAssertEqual("😀", String(ptypString: Data([0x3D, 0xD8, 0x00, 0xDE])))
    }

    func testEquality() {
        XCTAssertEqual(String8(bytes: Data([0x41]), codePage: 1252), String8(bytes: Data([0x41]), codePage: 1252))
        XCTAssertNotEqual(String8(bytes: Data([0x41]), codePage: 1252), String8(bytes: Data([0x41]), codePage: 1250))
    }
}
