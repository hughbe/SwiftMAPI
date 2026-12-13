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
