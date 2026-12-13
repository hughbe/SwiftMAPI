//
//  OneOffEntryFlags.swift
//
//
//  Created by Hugh Bellamy on 06/09/2020.
//

/// https://docs.microsoft.com/en-us/office/client-developer/outlook/mapi/one-off-entry-identifiers
/// The flags field can be set to the following values:
/// MAPI_ONE_OFF_NO_RICH_INFO
/// MAPI_ONE_OFF_UNICODE
public struct OneOffEntryFlags: OptionSet, Sendable {
    public let rawValue: UInt16

    public init(rawValue: UInt16) {
        self.rawValue = rawValue
    }

    /// The MAPI_ONE_OFF_NO_RICH_INFO flag is set if a recipient should not receive message content in the Transport Neutral
    /// Encapsulation Format (TNEF). This flag is set when MAPI_SEND_NO_RICH_INFO is passed to IAddrBook::CreateOneOff
    /// method.
    public static let noRichInfo = OneOffEntryFlags(rawValue: 0x0001)
    
    /// The MAPI_ONE_OFF_UNICODE flag is set if the display name and email address are Unicode strings.
    /// This flag is set when the MAPI_UNICODE is passed to IAddrBook::CreateOneOff. When the MAPI_UNICODE
    /// flag is not passed to CreateOneOff, MAPI assumes that the display name and email address strings are in the
    /// workstation's current ANSI character set. ANSI strings generally do not work well in messages that are sent
    /// between platforms using different character sets because the code page is not encoded in the entry identifier.
    /// To protect against this potential incompatibility, many address types are limited to only those characters that
    /// are common across multiple character sets. However, to ensure character set and platform compatibility, clients
    /// should use Unicode for the character strings in their messages.
    public static let unicode = OneOffEntryFlags(rawValue: 0x8000)
    
    /// [MS-OXCDATA] 2.2.5.1 L (1 bit): If set, the server cannot look up this user's email address in the address book.
    public static let noLookup = OneOffEntryFlags(rawValue: 0x1000)

    public static let all: OneOffEntryFlags = [.noRichInfo, .unicode]

    /// [MS-OXCDATA] 2.2.5.1 MAE (2 bits): the encoding used for Macintosh-specific data attachments: 0 = BinHex,
    /// 1 = UUENCODE, 2 = AppleSingle, 3 = AppleDouble (word values 0x0000, 0x0020, 0x0040 and 0x0060).
    /// The spec's bit masks (0x0C00 for MAE, 0x1E00 for Format, 0x0080 for U, ...) describe the two bytes read in wire
    /// order as a big-endian word; this type holds them read as a little-endian word, like the spec's "Word value" columns and
    /// MAPI_ONE_OFF_UNICODE (0x8000). The spec's MAE mask 0x0C00 disagrees with its own word values; the word values are
    /// used here.
    public var macAttachmentEncoding: UInt16 {
        return (rawValue & 0x0060) >> 5
    }

    /// [MS-OXCDATA] 2.2.5.1 Format (4 bits): the message format desired for this recipient: b'0011' (word value 0x0006)
    /// TextOnly, b'0111' (0x000E) HtmlOnly, b'1011' (0x0016) TextAndHtml.
    public var format: UInt16 {
        return (rawValue & 0x001E) >> 1
    }
}
