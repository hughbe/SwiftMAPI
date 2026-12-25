import CodePages
import CompressedRtf
import DataStream
import Foundation
import MAPI
import MAPITestSupport
import MimeReader

/// Reads one structure, body or message from an input that says which. The first byte is a `Kind`, and the rest is what it takes.
///
/// The structures come from the properties of a .msg file or PST, whose readers give them to MAPI without checking them. Read
/// from here, an input is a few dozen bytes instead of a whole file, so the fuzzer tries thousands a second.
public enum StructureFuzzer {
    public enum Kind: UInt8, CaseIterable, Sendable {
        /// One of `StructureParser.all`: its index, a `SizeChoice`, 4 bytes for its other arguments, and the data.
        case structure
        /// A message, as `FuzzMessage` reads it.
        case message
        /// The contents of a PidTagRtfCompressed value, for which the header and CRC are made.
        case compressedRtf
        /// A whole PidTagRtfCompressed value.
        case compressedRtfValue
        /// RTF, from which HTML or text may be extracted.
        case rtf
        /// A MIME message.
        case mime
        /// A CMS message ([RFC 5652]) or a certificate.
        case cms
        /// Text in a code page: its index in `codePages`, and the bytes.
        case codePage
        /// The value of a header field, a URL, or text with UUEncoded files in it.
        case text
    }

    /// The code pages Windows has, those CodePages reads and those it doesn't.
    public static let codePages: [UInt32] = (0 ... 65001).filter(CodePages.isSupported(codePage:)) + [0, 1, 708, 57002, 65000, 0xFFFF_FFFF]

    /// Reads an input. `fail` gets a line for each rule broken.
    public static func read(_ input: [UInt8], fail: (String) -> Void) {
        guard let first = input.first else {
            return
        }

        let rest = input[1...]
        switch Kind.allCases[Int(first) % Kind.allCases.count] {
        case .structure: readStructure(rest, fail: fail)
        case .message: readMessage(FuzzMessage(rest))
        case .compressedRtf: readRtf(try? CompressedRtf.decompressBytes(data: compressedRtfValue([UInt8](rest))))
        case .compressedRtfValue: readRtf(try? CompressedRtf.decompressBytes(data: Data(rest)))
        case .rtf: readRtf([UInt8](rest))
        case .mime: readMime(MimeEntity(bytes: [UInt8](rest)), depth: 0)
        case .cms: readCms(Data(rest))
        case .codePage: readText(rest)
        case .text: readFields(String(decoding: rest, as: UTF8.self))
        }
    }

    // MARK: - Structures

    private static func readStructure(_ input: ArraySlice<UInt8>, fail: (String) -> Void) {
        guard input.count >= 6 else {
            return
        }

        let bytes = [UInt8](input), data = [UInt8](bytes[6...])
        let parser = StructureParser.all[Int(bytes[0]) % StructureParser.all.count]
        let word = bytes[2 ..< 6].reversed().reduce(UInt32(0)) { $0 << 8 | UInt32($1) }
        let sizes = StructureParser.Arguments.sizes(remaining: data.count)
        let types = StructureParser.Arguments.propertyTypes
        let arguments = StructureParser.Arguments(
            size: sizes[Int(bytes[1]) % sizes.count], word: word, propertyType: types[Int(word % UInt32(types.count))],
            contactType: .init(rawValue: word % 6) ?? .user)
        var stream = DataStream(data)
        guard let value = try? parser.parse(&stream, arguments) else {
            return
        }

        if stream.position > data.count {
            fail("\(parser.name) reads past the end of its data")
        }
        _ = "\(value)"
        if let entryID = value as? any EntryID {
            checkWriting(entryID, fail: fail)
        }
    }

    /// An EntryID that was read can be written, and reads the same.
    private static func checkWriting<E: EntryID>(_ entryID: E, fail: (String) -> Void) {
        var output = OutputDataStream()
        entryID.write(to: &output)
        let written = output.data
        if written.count != entryID.dataSize {
            fail("\(E.self) writes \(written.count) bytes, but its dataSize is \(entryID.dataSize)")
        }
        var stream = DataStream(written)
        guard let same = try? E(dataStream: &stream, size: written.count) else {
            return fail("\(E.self) can't read what it writes")
        }
        if "\(same)" != "\(entryID)" {
            fail("\(E.self) reads what it writes differently")
        }
    }

    // MARK: - Messages

    static func readMessage(_ message: FuzzMessage) {
        message.readEveryProperty { _, value in _ = "\(value)" }
        _ = (message.htmlBody, message.textBody, message.rtfEncapsulation)
        for attachment in message.readableAttachments {
            attachment.readEveryProperty { _, value in _ = "\(value)" }
            _ = attachment.attachContentId.flatMap { message.attachment(contentId: $0) }
            _ = attachment.attachContentLocation.flatMap { message.attachment(url: $0) }
        }
        _ = (message.attachment(contentId: "cid:image%30"), message.attachment(url: "../1.jpg", baseURL: "http://a/b/c"))
        if let security = message.security {
            _ = "\(security)"
        }
    }

    // MARK: - Bodies

    /// [MS-OXRTFCP] 2.1.3.1.1: a compressed value with these contents, with the sizes and CRC its header needs.
    public static func compressedRtfValue(_ contents: [UInt8]) -> Data {
        var crc: UInt32 = 0
        for byte in contents {
            crc ^= UInt32(byte)
            for _ in 0 ..< 8 {
                crc = crc & 1 != 0 ? crc >> 1 ^ 0xEDB8_8320 : crc >> 1
            }
        }
        var output = OutputDataStream()
        output.write(UInt32(contents.count + 12), endianess: .littleEndian)
        output.write(UInt32(contents.count * 2), endianess: .littleEndian)
        output.write(0x75465A4C as UInt32, endianess: .littleEndian)
        output.write(crc, endianess: .littleEndian)
        output.write(contents)
        return output.data
    }

    private static func readRtf(_ rtf: [UInt8]?) {
        guard let rtf else {
            return
        }
        _ = (EncapsulatedRtf.encapsulation(of: rtf), EncapsulatedRtf.html(from: rtf), EncapsulatedRtf.text(from: rtf))
    }

    private static func readText(_ input: ArraySlice<UInt8>) {
        guard let first = input.first else {
            return
        }
        let codePage = codePages[Int(first) % codePages.count], bytes = input.dropFirst()
        _ = (CodePages.decode(bytes, codePage: codePage), CodePages.decodeLeniently(bytes, codePage: codePage))
        _ = (CodePages.isMultiByte(codePage: codePage), CodePages.decodeWindows1252(bytes))
        _ = String8(bytes: Data(bytes), codePage: codePage).string(codePage: codePage)
    }

    // MARK: - MIME

    private static func readMime(_ entity: MimeEntity, depth: Int) {
        _ = (entity.source, entity.body, entity.preamble, entity.epilogue, entity.decodedBody, entity.text)
        _ = entity.headers.map(\.value)
        _ = (entity.contentTransferEncoding, entity.contentDisposition, entity.filename, entity.contentId, entity.contentLocation)
        _ = (entity.contentBase, entity.baseURL, entity.isAttachment, entity.subject, entity.date, entity.messageId)
        _ = (entity.from, entity.sender, entity.replyTo, entity.to, entity.cc, entity.bcc)
        _ = (entity.allIssues, entity.textBody, entity.htmlBody, entity.attachments, entity.textBodyAndUUEncodedFiles)
        _ = (entity.part(contentId: "a@b"), entity.part(url: "1.jpg"))
        for signature in entity.dkimSignatures {
            read(signature)
            _ = (signature.signedHeader(of: entity), signature.canonicalBody(of: entity), signature.signedBody(of: entity))
        }
        if let signed = entity.signed {
            _ = (signed.signedData, signed.protocol, signed.micalg, CmsContentInfo(data: signed.signature.decodedBody)?.signedData)
        }
        if let opaque = entity.opaqueSigned {
            read(opaque.signedData)
        }
        if let enveloped = entity.envelopedData {
            read(enveloped)
        }
        guard depth < 8 else {
            return
        }
        for part in entity.parts {
            readMime(part, depth: depth + 1)
        }
        if let embedded = entity.embeddedMessage {
            readMime(embedded, depth: depth + 1)
        }
    }

    private static func read(_ signature: DkimSignature) {
        _ = (signature.domain, signature.selector, signature.identity, signature.algorithm, signature.hashAlgorithm, signature.signedFields)
        _ = (signature.signature, signature.bodyHash, signature.bodyLength, signature.date, signature.expirationDate, signature.publicKeyName)
        _ = (signature.headerCanonicalization, signature.bodyCanonicalization)
    }

    private static func readCms(_ data: Data) {
        _ = (CmsIssuerAndSerialNumber(certificate: data), CmsRecipientIdentifier.subjectKeyIdentifier(ofCertificate: data))
        if let message = CmsContentInfo(data: data) {
            _ = message.kind
            _ = message.signedData.map(read)
            _ = message.envelopedData.map(read)
        }
        if let signed = MimeOpaqueSigned(cms: data), let content = signed.content {
            readMime(content, depth: 4)
        }
    }

    private static func read(_ data: CmsSignedData) {
        for signer in data.signers {
            _ = data.certificate(for: signer)
            read(signer.signatureAlgorithmIdentifier)
        }
    }

    private static func read(_ data: CmsEnvelopedData) {
        read(data.contentEncryptionAlgorithm)
        _ = "\(data.recipients)"
        for case let .keyTransport(recipient) in data.recipients {
            read(recipient.keyEncryptionAlgorithm)
            _ = recipient.recipient.matches(certificate: recipient.encryptedKey)
        }
    }

    private static func read(_ algorithm: CmsAlgorithmIdentifier) {
        _ = (algorithm.initializationVector, algorithm.gcmParameters, algorithm.oaepHashAlgorithm, algorithm.keyWrapAlgorithm)
    }

    // MARK: - Header fields

    private static func readFields(_ text: String) {
        for address in MailAddress.parseList(text) {
            _ = address.description
        }
        if let type = MimeContentType(headerValue: text) {
            _ = (type.mimeType, type.charset, type.boundary, type.isMultipart)
        }
        if let disposition = MimeContentDisposition(headerValue: text) {
            _ = (disposition.filename, disposition.isAttachment, disposition.isInline)
        }
        if let signature = DkimSignature(text) {
            read(signature)
        }
        if let key = DkimPublicKey(record: text) {
            _ = (key.keyType, key.hashAlgorithms, key.services, key.isTesting, key.isRevoked, key.data, key.rsaPublicKey)
        }
        _ = MimeHeader(name: "Subject", rawValue: text).value
        _ = (MimeURL.resolve(text), MimeURL.resolve(text, base: "http://a/b/c/d;p?q"), MimeURL.resolve("../g", base: text))
        _ = UUEncodedFile.extract(from: text)
        _ = CodePages.codePage(charset: text)
    }
}
