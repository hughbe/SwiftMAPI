import Foundation
import MAPI
import MAPITestSupport
import MimeReader
import XCTest
@testable import MAPIFuzzSupport

final class StructureFuzzerTests: XCTestCase {
    /// The examples break none of the rules, and there are some of every kind.
    func testSeeds() {
        let seeds = StructureSeeds.all
        XCTAssertEqual(StructureFuzzer.Kind.allCases.map(\.rawValue), Set(seeds.map { $0[0] }).sorted())
        for (index, seed) in seeds.enumerated() {
            StructureFuzzer.read(seed) { XCTFail("seed \(index): \($0)") }
        }
    }

    func testSeedsAreRead() throws {
        XCTAssertGreaterThan(StructureSeeds.structures.count, StructureParser.all.count)
        let signed = try XCTUnwrap(CmsContentInfo(data: Data(StructureSeeds.signedData))?.signedData)
        XCTAssertEqual(2, signed.signers.count)
        XCTAssertNotNil(signed.certificate(for: signed.signers[0]))
        XCTAssertNotNil(signed.certificate(for: signed.signers[1]))
        let enveloped = try XCTUnwrap(CmsContentInfo(data: Data(StructureSeeds.envelopedData))?.envelopedData)
        XCTAssertEqual(2, enveloped.recipients.count)
        XCTAssertNotNil(enveloped.contentEncryptionAlgorithm.gcmParameters)
        XCTAssertNotNil(MimeEntity(data: Data(StructureSeeds.signedMessage)).signed)
    }

    /// Every kind of value a property asks for can be made, so every accessor can be given one.
    func testEveryPropertyCanHaveAValue() {
        XCTAssertGreaterThan(FuzzMessage.keys.count, 900)
        XCTAssertEqual([], FuzzMessage.keys.filter { $0.type == nil })
        var names = Set<String>()
        for seed in StructureSeeds.messages {
            FuzzMessage(seed.dropFirst()).readEveryProperty { name, _ in names.insert(name) }
        }
        XCTAssertGreaterThan(names.count, 1200)
    }

    func testMessage() throws {
        let key = try XCTUnwrap(FuzzMessage.keys.firstIndex { $0.name == .id(PropertyId.tagSubject.rawValue) })
        let message = FuzzMessage(FuzzMessage.input([(key, [0x61]), (key, [0x62])], attachments: [1])[...])
        XCTAssertEqual("a", message.subject)
        XCTAssertEqual(["b"], message.readableAttachments.map(\.subject))
    }

    /// The header made for compressed contents is one CompressedRtf accepts.
    func testCompressedRtf() throws {
        let key = try XCTUnwrap(FuzzMessage.keys.firstIndex { $0.name == .id(PropertyId.tagRtfCompressed.rawValue) })
        let value = [UInt8](StructureFuzzer.compressedRtfValue(StructureSeeds.literals(StructureSeeds.rtfHtml)))
        let message = FuzzMessage(FuzzMessage.input([(key, value)])[...])
        XCTAssertEqual(Data(StructureSeeds.rtfHtml.utf8), message.rtfBody)
        XCTAssertTrue(try XCTUnwrap(message.htmlBody).hasPrefix("<p class=\"a\">a\u{E9}"), message.htmlBody ?? "")
    }
}
