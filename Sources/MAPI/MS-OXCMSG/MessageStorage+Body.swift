//
//  MessageStorage+Body.swift
//
//
//  Created by Hugh Bellamy on 13/12/2026.
//

import CompressedRtf
import Foundation
#if canImport(Darwin)
import CoreFoundation
#endif

/// [MS-OXCMSG] 2.2.1.56 Body Properties, read as text.
public extension MessageStorage {
    /// The RTF body: PidTagRtfCompressed, decompressed as [MS-OXRTFCP] specifies. Nil if the message has none or it cannot be
    /// decompressed.
    ///
    /// The bytes are RTF as [MSFT-RTF] defines it, in the code pages it names. Outlook often stores an HTML or plain text message
    /// as RTF that encapsulates the original ([MS-OXRTFEX]): `rtfEncapsulation` says which, and `htmlBody` extracts the HTML.
    var rtfBody: Data? {
        guard let compressed = rtfCompressed, let bytes = try? CompressedRtf.decompressBytes(data: compressed) else {
            return nil
        }

        return Data(bytes)
    }

    /// Whether the RTF body encapsulates HTML or plain text ([MS-OXRTFEX] 2.2.3.1), or nil if it is plain RTF or absent.
    var rtfEncapsulation: RtfEncapsulation? {
        return rtfBody.flatMap { EncapsulatedRtf.encapsulation(of: $0) }
    }

    /// The HTML body as text.
    ///
    /// This is PidTagBodyHtml if the message has it, decoded with PidTagInternetCodepage if it is stored as bytes. Otherwise it is
    /// the HTML that the RTF body encapsulates ([MS-OXRTFEX] 2.2.3.2), which is how Outlook stores most HTML messages. Nil if
    /// the message has neither.
    ///
    /// `bodyHtml` is PidTagBodyHtml's bytes alone.
    var htmlBody: String? {
        if let string: String = getProperty(id: .tagBodyHtml) {
            return string
        }
        if let data = bodyHtml {
            return decodeHtml(data)
        }

        return rtfBody.flatMap { EncapsulatedRtf.html(from: $0) }
    }

    /// The plain text body: PidTagBody if the message has it, or else the plain text that its RTF body was made from
    /// ([MS-OXRTFEX] 2.2.3.3). Nil if the message has neither.
    ///
    /// Text from the RTF body is the original apart from changes the RTF writer made, such as leaving out a final line break.
    /// An HTML or RTF message without PidTagBody has no plain text body: this does not convert HTML or RTF to text.
    var textBody: String? {
        if let body = body {
            return body
        }

        return rtfBody.flatMap { EncapsulatedRtf.text(from: $0) }
    }

    /// The format of the message's best body: the stored body most like the original message, by [MS-OXBBODY] 2.1.3.1's Best
    /// Body Algorithm. Nil if the message has no body, or if the algorithm's result is undefined for it.
    ///
    /// The algorithm is defined for a server, which can give a body format the message doesn't store. Here a body is found if
    /// the message stores it, with two exceptions, both for HTML messages as Outlook 2003 and later store them in PST files:
    /// - HTML is found if PidTagHtml is stored, or if the RTF body encapsulates HTML ([MS-OXRTFEX]), which a server gives as
    ///   PidTagHtml. Outlook stores many HTML messages as plain text and RTF that encapsulates the HTML, with PidTagRtfInSync
    ///   FALSE, and the table's row 9.1 would make each plain text.
    /// - A message with plain text and HTML but no RTF is HTML, not plain text (the table's last row). Outlook stores many HTML
    ///   messages this way, also with PidTagRtfInSync FALSE.
    ///
    /// [MS-OXBBODY] 2.1.3.3 For an S/MIME message whose PidTagMessageClass is "IPM.Note.SMIME", which keeps its content
    /// encrypted in an attachment, the result is undefined and this is nil. 2.1.3.4 For a rights-managed message
    /// (PidNameContentClass "rpmsg.message"), the body is boilerplate text for clients that can't read it, and the real body
    /// is encrypted in an attachment.
    var bestBodyFormat: BodyFormat? {
        if let messageClass = messageClass, messageClass.caseInsensitiveCompare("IPM.Note.SMIME") == .orderedSame {
            return nil
        }

        // [MS-OXBBODY] 2.1.3.1 Step 1: if PidTagNativeBody is 1, 2 or 3, it names the best body.
        switch nativeBody {
        case .plainText?:
            return .plainText
        case .rtf?:
            return .rtf
        case .html?:
            return .html
        default:
            break
        }

        // Step 2.
        let plain = body != nil
        let rtf = rtfCompressed != nil
        // PidTagHtml is PtypBinary, but a .msg file can store it as a string.
        let html = bodyHtml != nil || (getProperty(id: .tagBodyHtml) as String?) != nil || rtfEncapsulation == .html
        let rtfInSync = self.rtfInSync ?? false

        // Step 3, in the table's order. Rows 2 to 5 need NotEnoughMemory, which a stored property never is.
        switch (plain, rtf, html) {
        case (false, false, false):
            return nil // 1
        case (_, true, true):
            return rtfInSync ? .rtf : .html // 6, 7
        case (true, true, false):
            return rtfInSync ? .rtf : .plainText // 8, 9.1
        case (false, true, false):
            return .rtf // 9.2
        case (true, false, false):
            return .plainText // 9.3
        case (false, false, true):
            return .html // 9.4
        case (true, false, true):
            // 10 would be plain text: see above.
            return .html
        }
    }

    /// The message's best body ([MS-OXBBODY]), as HTML, plain text or RTF. Nil if the message has no body, or if the
    /// algorithm's result is undefined for it.
    ///
    /// [MS-OXBBODY] 2.1.3.2 When the best body is RTF made from HTML or plain text ([MS-OXRTFEX]), this is that HTML or plain
    /// text, so `.rtf` is only RTF written as RTF. HTML is `htmlBody`, plain text `textBody` and RTF `rtfBody`. If the best
    /// body can't be read, such as damaged compressed RTF, this is the first of the others that can: HTML, then plain text,
    /// then RTF.
    var bestBody: MessageBody? {
        guard let format = bestBodyFormat else {
            return nil
        }

        func rtfContent() -> MessageBody? {
            guard let rtf = rtfBody else {
                return nil
            }

            switch EncapsulatedRtf.encapsulation(of: rtf) {
            case .html?:
                return EncapsulatedRtf.html(from: rtf).map(MessageBody.html)
            case .text?:
                return EncapsulatedRtf.text(from: rtf).map(MessageBody.text)
            case nil:
                return .rtf(rtf)
            }
        }

        let best: MessageBody?
        switch format {
        case .plainText:
            best = body.map(MessageBody.text)
        case .rtf:
            best = rtfContent()
        case .html:
            best = htmlBody.map(MessageBody.html)
        }

        return best ?? htmlBody.map(MessageBody.html) ?? textBody.map(MessageBody.text) ?? rtfContent()
    }

    /// [MS-OXCMSG] 2.2.1.56.6 PidTagInternetCodepage is the code page of a PidTagBodyHtml stored as bytes. Without it, or if the
    /// bytes are not valid in it, the HTML is read as UTF-8, then Windows-1252, then ISO 8859-1, which decodes any bytes.
    private func decodeHtml(_ data: Data) -> String {
        if let codePage = internetCodepage,
           let encoding = InternetCodePage.encoding(UInt32(bitPattern: codePage)),
           let string = String(data: data, encoding: encoding) {
            return string
        }

        return String(data: data, encoding: .utf8) ?? String(data: data, encoding: .windowsCP1252) ??
            String(String.UnicodeScalarView(data.map { Unicode.Scalar($0) }))
    }
}

/// [MS-OXBBODY] 2.1.3.1 The formats a message body can be stored in.
public enum BodyFormat: Equatable, Sendable {
    /// PidTagBody.
    case plainText
    /// PidTagRtfCompressed.
    case rtf
    /// PidTagHtml.
    case html
}

/// A message body, as `MessageStorage.bestBody` reads it.
public enum MessageBody: Equatable, Sendable {
    /// Plain text: PidTagBody, or the plain text that the RTF body was made from.
    case text(String)
    /// HTML: PidTagHtml, or the HTML that the RTF body encapsulates.
    case html(String)
    /// RTF that wasn't made from HTML or plain text: the decompressed RTF body.
    case rtf(Data)
}

/// The string encodings of Windows code pages, as PidTagInternetCodepage names them.
internal enum InternetCodePage {
    static func encoding(_ codePage: UInt32) -> String.Encoding? {
        switch codePage {
        case 1200: return .utf16LittleEndian
        case 1201: return .utf16BigEndian
        case 1250: return .windowsCP1250
        case 1251: return .windowsCP1251
        case 1252: return .windowsCP1252
        case 1253: return .windowsCP1253
        case 1254: return .windowsCP1254
        case 932: return .shiftJIS
        case 10000: return .macOSRoman
        case 20127: return .ascii
        case 20932, 51932: return .japaneseEUC
        case 28591: return .isoLatin1
        case 28592: return .isoLatin2
        case 50220, 50221, 50222: return .iso2022JP
        case 65001: return .utf8
        default:
            #if canImport(Darwin)
            let encoding = CFStringConvertWindowsCodepageToEncoding(codePage)
            guard encoding != kCFStringEncodingInvalidId else {
                return nil
            }

            return String.Encoding(rawValue: CFStringConvertEncodingToNSStringEncoding(encoding))
            #else
            return nil
            #endif
        }
    }
}
