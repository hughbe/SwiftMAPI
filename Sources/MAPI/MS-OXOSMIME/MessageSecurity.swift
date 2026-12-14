//
//  MessageSecurity.swift
//
//
//  Created by Hugh Bellamy on 14/12/2026.
//

import Foundation
import MimeReader

/// [MS-OXOSMIME] How a message is signed or encrypted: `MessageWithAttachments.security`.
public enum MessageSecurity: Sendable {
    /// [RFC 1847] Clear-signed with S/MIME ([RFC 8551]) or PGP/MIME ([RFC 3156]): a multipart/signed MIME message,
    /// whose `signed` gives the signed content and the signature. Its `textBody`, `htmlBody`, `attachments` and
    /// `part(contentId:)` read the signed content. The signature is not verified.
    case clearSigned(MimeEntity)

    /// [RFC 8551] 3.5.2 Opaque-signed S/MIME: the signed MIME entity is inside CMS SignedData ([RFC 5652] 5). `content`
    /// is the MIME entity, and `signedData` gives the certificates and signers. The signature is not verified.
    case opaqueSigned(MimeOpaqueSigned)

    /// [RFC 8551] Encrypted S/MIME: CMS EnvelopedData ([RFC 5652] 6) or AuthEnvelopedData ([RFC 5083]), which only the
    /// recipient's private key can decrypt.
    case encrypted(Data)

    /// An S/MIME attachment whose CMS content type is not one of the above, that cannot be read, or that is not CMS
    /// data at all.
    case unknown(Data)
}
