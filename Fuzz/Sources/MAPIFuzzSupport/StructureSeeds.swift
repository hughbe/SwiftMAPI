import DataStream
import Foundation
import MAPI
import MAPITestSupport
import MimeReader

/// The inputs the fuzzer starts from: the examples in the specifications, given to each parser that reads them and to each property
/// that holds one, and small bodies, MIME messages and CMS messages made here.
public enum StructureSeeds {
    public static let all: [[UInt8]] = structures + messages + bodies + mime + cms + texts

    private static func input(_ kind: StructureFuzzer.Kind, _ bytes: [UInt8]) -> [UInt8] {
        return [kind.rawValue] + bytes
    }

    /// Each example, for each parser that reads it.
    static var structures: [[UInt8]] {
        return StructureParser.all.enumerated().flatMap { index, parser in
            // Any 4 bytes are a property tag, so parsers of small structures read every example.
            FuzzSeeds.all.filter { seed in
                var stream = DataStream(seed)
                let arguments = StructureParser.Arguments(size: seed.count, word: 0x3009, propertyType: .binary, contactType: .user)
                return (try? parser.parse(&stream, arguments)) != nil && stream.position * 2 >= seed.count
            }.prefix(8).map { input(.structure, [UInt8(index), 0, 0x09, 0x30, 0, 0] + $0) }
        }
    }

    /// Each property with a value, and each binary property with the examples it holds.
    static var messages: [[UInt8]] {
        var inputs: [[UInt8]] = []
        for (index, key) in FuzzMessage.keys.enumerated() {
            let small: [UInt8] = key.type == 6 ? Array("IPM.Note".utf8) : [1, 0, 0, 0, 0, 0, 0, 0]
            inputs.append(input(.message, FuzzMessage.input([(index, small)])))
            guard [7, 15, 18, 19].contains(key.type) else {
                continue
            }
            let parsed = FuzzSeeds.all.filter { $0.count < 256 }.map { key.type == 15 ? [UInt8($0.count)] + $0 : $0 }.filter { seed in
                var isParsed = false
                FuzzMessage(FuzzMessage.input([(index, seed)])[...]).readEveryProperty { _, value in
                    isParsed = isParsed || !(value is Data || value is [Data])
                }
                return isParsed
            }
            inputs += parsed.prefix(4).map { input(.message, FuzzMessage.input([(index, $0)])) }
        }

        // A message whose body is a signed message in its attachment, and one with an inline image.
        func key(_ id: PropertyId) -> Int {
            return FuzzMessage.keys.firstIndex { $0.name == .id(id.rawValue) }!
        }
        for (messageClass, type, data) in [("IPM.Note.SMIME.MultipartSigned", "multipart/signed", signedMessage),
                                           ("IPM.Note.SMIME", "application/pkcs7-mime", signedData), ("IPM.Note.SMIME", "application/pkcs7-mime", envelopedData)] {
            inputs.append(input(.message, FuzzMessage.input([
                (key(.tagMessageClass), Array(messageClass.utf8)), (key(.tagAttachMimeTag), Array(type.utf8)),
                (key(.tagAttachMethod), [1, 0, 0, 0]), (key(.tagAttachDataBinary), data)
            ], attachments: [1])))
        }
        inputs.append(input(.message, FuzzMessage.input([
            (key(.tagBodyHtml), Array(html.utf8)), (key(.tagInternetCodepage), [0xE9, 0xFD, 0, 0]), (key(.tagBodyContentLocation), Array("http://a/".utf8)),
            (key(.tagAttachContentId), Array("a@b".utf8)), (key(.tagAttachContentLocation), Array("1.jpg".utf8))
        ], attachments: [3])))
        inputs.append(input(.message, FuzzMessage.input([(key(.tagRtfCompressed), [UInt8](StructureFuzzer.compressedRtfValue(literals(rtfHtml))))])))
        return inputs
    }

    // MARK: - Bodies

    static let html = "<html><head><meta charset=utf-8></head><body><img src=\"cid:a@b\">&nbsp;\u{E9}</body></html>"
    static let rtfHtml = #"""
    {\rtf1\ansi\ansicpg1252\fromhtml1 \deff0{\fonttbl{\f0\fswiss Arial;}{\f1\fmodern\fcharset128 MS Gothic;}}{\colortbl\red0\green0\blue0;}
    {\*\generator Outlook;}{\*\htmltag64 <p class="a">}\htmlrtf \pard\plain\htmlrtf0 a\'e9 \u8364?{\*\mhtmltag84 <img src="1.jpg">}
    {\*\htmltag84 <img src="cid:a@b">}\f1 \'82\'a0\f0\uc2\u-10179 ??\bin3 abc\tab\line\par {\*\htmltag240 &nbsp;}\lquote\rquote\emdash\~{\*\htmltag72 </p>}}
    """#
    static let rtfText = #"{\rtf1\ansi\fromtext \deff0{\fonttbl{\f0\fswiss Arial;}}\pard a\'e9\par b\tab c\line\{\\\}}"#

    /// [MS-OXRTFCP] 2.2.2: compressed contents that are all literals, but for a reference to the initial dictionary and the end.
    static func literals(_ text: String) -> [UInt8] {
        let bytes = Array(text.utf8)
        var output: [UInt8] = []
        for start in stride(from: 0, to: bytes.count, by: 8) {
            let run = bytes[start ..< min(start + 8, bytes.count)]
            output += [run.count == 8 ? 0 : 1 << UInt8(run.count)] + run
        }
        // The dictionary starts with 207 bytes. A reference to the place being written to ends the contents.
        let end = (207 + bytes.count) % 4096
        return output + (bytes.count % 8 == 0 ? [1] : []) + [UInt8(end >> 4), UInt8(end & 0xF) << 4]
    }

    static var bodies: [[UInt8]] {
        return [rtfHtml, rtfText, #"{\rtf1\ansi plain\par}"#].flatMap { text in
            [input(.rtf, Array(text.utf8)), input(.compressedRtf, literals(text)),
             input(.compressedRtfValue, [UInt8](StructureFuzzer.compressedRtfValue(literals(text)))),
             input(.compressedRtfValue, [0, 1, 0, 0, 0, 1, 0, 0, 0x4D, 0x45, 0x4C, 0x41, 0, 0, 0, 0] + Array(text.utf8))]
        } + StructureFuzzer.codePages.indices.prefix(256).map {
            input(.codePage, [UInt8($0)] + [0x61, 0x82, 0xA0, 0x81, 0x30, 0x81, 0x30, 0x1B, 0x24, 0x42, 0x24, 0x22, 0x1B, 0x28, 0x42, 0x2B, 0x41, 0x4F, 0x6B, 0x2D, 0xE9, 0xFF])
        }
    }

    // MARK: - MIME

    static var mime: [[UInt8]] {
        let image = MimePart.attachment(Data([0xFF, 0xD8]), name: "1\u{E9}.jpg", contentId: "a@b", isInline: true)
        let body = MimePart(related: [MimePart(alternatives: [.text("a\u{E9}"), .html(html)]), image])
        let whole = MimePart(mixed: [body, .attachedMessage(MimePart.text("b").messageData(), name: "b.eml")]).messageData()
        let headers = """
        From: "A, B" <a@b.c> (comment)\r\nSender: =?utf-8?Q?=C3=A9?= <a@[1.2.3.4]>\r\nTo: Group: a@b, c <d@e>;, f@g\r\nCc: undisclosed-recipients:;\r
        Subject: =?iso-8859-1?B?6Q==?= =?utf-8?q?b?=\r\nDate: Fri, 25 Dec 2026 08:00:00 +0100 (CET)\r\nMessage-ID: <a@b>\r\nMIME-Version: 1.0\r
        DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/simple; d=b.c; s=s1; l=2; t=1; x=2;\r\n h=From:To:Subject; bh=AAAA; b=BBBB\r\n
        """
        return [whole, Data(headers.utf8) + whole, Data(headers.utf8) + Data("Content-Type: text/plain\r\n\r\na  \r\n\r\n".utf8), Data(signedMessage),
                Data("Content-Type: application/pkcs7-mime\r\nContent-Transfer-Encoding: base64\r\n\r\n\(Data(signedData).base64EncodedString())\r\n".utf8),
                Data("Content-Type: text/plain\r\nContent-Transfer-Encoding: quoted-printable\r\n\r\na=E9=\r\nb\r\nbegin 644 a.txt\r\n#0V%T\r\n`\r\nend\r\n".utf8)]
            .map { input(.mime, [UInt8]($0)) }
    }

    static let signedMessage = Array("""
    Content-Type: multipart/signed; protocol="application/pkcs7-signature"; micalg=sha-256; boundary="x"\r\n\r\n--x\r\nContent-Type: text/plain\r\n\r\na\r\n--x\r
    Content-Type: application/pkcs7-signature; name="smime.p7s"\r\nContent-Transfer-Encoding: base64\r\n\r\n\(Data(signedData).base64EncodedString())\r\n--x--\r\n
    """.utf8)

    // MARK: - CMS

    /// [X.690] An element in DER.
    static func der(_ tag: UInt8, _ contents: [UInt8]...) -> [UInt8] {
        let bytes = contents.flatMap { $0 }, count = bytes.count
        let length: [UInt8] = count < 0x80 ? [UInt8(count)] : count < 0x100 ? [0x81, UInt8(count)] : [0x82, UInt8(count >> 8), UInt8(count & 0xFF)]
        return [tag] + length + bytes
    }

    /// The OID 1.2.840.113549 followed by these.
    private static func rsa(_ rest: UInt8...) -> [UInt8] {
        return der(0x06, [0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D] + rest)
    }

    private static let sha256 = der(0x30, der(0x06, [0x60, 0x86, 0x48, 0x01, 0x65, 0x03, 0x04, 0x02, 0x01]), [0x05, 0x00])
    private static let issuer = der(0x30, der(0x31, der(0x30, der(0x06, [0x55, 0x04, 0x03]), der(0x0C, [0x41]))))
    private static let time = der(0x17, Array("261225080000Z".utf8))

    static let certificate = der(
        0x30, der(0x30, der(0xA0, der(0x02, [2])), der(0x02, [1]), sha256, issuer, der(0x30, time, time), issuer,
                  der(0x30, der(0x30, rsa(1, 1, 1), [0x05, 0x00]), der(0x03, [0, 1, 2])),
                  der(0xA3, der(0x30, der(0x30, der(0x06, [0x55, 0x1D, 0x0E]), der(0x04, der(0x04, [1, 2, 3, 4])))))),
        sha256, der(0x03, [0, 1]))

    static let signedData: [UInt8] = {
        let attributes = der(0xA0, der(0x30, rsa(1, 9, 3), der(0x31, rsa(1, 7, 1))), der(0x30, rsa(1, 9, 5), der(0x31, time)),
                             der(0x30, rsa(1, 9, 4), der(0x31, der(0x04, [UInt8](repeating: 1, count: 32)))))
        let signer = der(0x30, der(0x02, [1]), der(0x30, issuer, der(0x02, [1])), sha256, attributes, der(0x30, rsa(1, 1, 1), [0x05, 0x00]), der(0x04, [9]))
        let other = der(0x30, der(0x02, [3]), der(0x80, [1, 2, 3, 4]), sha256, der(0x30, rsa(1, 1, 10)), der(0x04, [9]))
        let content = der(0x30, rsa(1, 7, 1), der(0xA0, der(0x04, Array("Content-Type: text/plain\r\n\r\na".utf8))))
        return der(0x30, rsa(1, 7, 2), der(0xA0, der(0x30, der(0x02, [1]), der(0x31, sha256), content, der(0xA0, certificate), der(0x31, signer, other))))
    }()

    static let envelopedData: [UInt8] = {
        let oaep = der(0x30, rsa(1, 1, 7), der(0x30, der(0xA0, sha256)))
        let transport = der(0x30, der(0x02, [0]), der(0x30, issuer, der(0x02, [1])), oaep, der(0x04, [1, 2, 3]))
        let wrap = der(0x30, der(0x06, [0x60, 0x86, 0x48, 0x01, 0x65, 0x03, 0x04, 0x01, 0x05]))
        let agreement = der(0xA1, der(0x02, [3]), der(0xA0, der(0xA1, der(0x30, der(0x06, [0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x02, 0x01])), der(0x03, [0, 4, 1]))),
                            der(0xA1, der(0x04, [1])), der(0x30, der(0x06, [0x2B, 0x81, 0x04, 0x01, 0x0B, 0x01]), wrap),
                            der(0x30, der(0x30, der(0xA0, der(0x04, [1, 2, 3, 4])), der(0x04, [5]))))
        let gcm = der(0x30, der(0x06, [0x60, 0x86, 0x48, 0x01, 0x65, 0x03, 0x04, 0x01, 0x2E]), der(0x30, der(0x04, [UInt8](repeating: 1, count: 12)), der(0x02, [16])))
        return der(0x30, rsa(1, 7, 3), der(0xA0, der(0x30, der(0x02, [2]), der(0x31, transport, agreement), der(0x30, rsa(1, 7, 1), gcm, der(0x80, [1, 2, 3])))))
    }()

    static var cms: [[UInt8]] {
        return [certificate, signedData, envelopedData].map { input(.cms, $0) }
    }

    // MARK: - Header fields

    static var texts: [[UInt8]] {
        return ["\"A, B\" <a@b.c> (comment (nested)), Group: a@b, c <d@e>;, <@x,@y:f@g>, \"q\\\"\"@h", "text/plain; charset=\"us-ascii\"; name*0*=utf-8'en'%C3; name*1*=%A9",
                "attachment; filename=\"a.txt\"; size=3", "v=1; a=rsa-sha256; c=relaxed; d=b.c; s=s; h=From:To; bh=AAAA; b=BB BB; l=1; t=1; x=2; i=@b.c",
                "v=DKIM1; k=rsa; h=sha256; s=email; t=y:s; p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQ==", "http://a@b:1/c/./d/../e;p?q#f", "../../g?y#s",
                "text\r\nbegin 644 a.txt\r\n#0V%T\r\n`\r\nend\r\nmore\r\nbegin-base64 644 b\r\nQ2F0\r\n====\r\n", "=?utf-8?B?w6k=?= =?iso-2022-jp?B?GyRCJCIbKEI=?=", "iso-8859-15"]
            .map { input(.text, Array($0.utf8)) }
    }
}
