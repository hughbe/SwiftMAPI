//
//  String8.swift
//
//
//  Created by Hugh Bellamy on 15/12/2026.
//

import CodePages
import Foundation

/// [MS-OXCDATA] 2.11.1 A PtypString8 value: 8-bit text in a code page. It keeps the bytes as they were stored, the code
/// page they were decoded with, and their text.
///
/// The text is decoded with [CodePages](https://github.com/hughbe/CodePages), so it is the same on every platform. Bytes
/// that aren't valid in the code page are read as UTF-8 if they are valid UTF-8, and as Windows-1252 otherwise. If a file
/// names the wrong code page, ``string(codePage:)`` decodes the bytes with another.
///
/// MsgReader and TnefReader give PtypString8 values as `String8`, and so does ``PropertyValue``.
public struct String8: Hashable, Sendable, CustomStringConvertible {
    /// The code page used when a message names none, or one that can't decode PtypString8 values: Windows-1252, the code
    /// page of Western-language Windows.
    public static let defaultCodePage: UInt32 = 1252

    /// Whether `codePage`, such as the value of PidTagMessageCodepage, can decode PtypString8 values. UTF-16 and UTF-32
    /// can't, because a PtypString8 ends at its first zero byte.
    public static func isSupported(codePage: UInt32) -> Bool {
        return CodePages.isMultiByte(codePage: codePage)
    }

    /// The bytes as stored, up to the first NUL.
    public let bytes: Data

    /// The Windows code page ``string`` was decoded with, such as 1252.
    public let codePage: UInt32

    /// The text.
    public let string: String

    /// Decodes `bytes` with `codePage`. [MS-OXCDATA] 2.11.1: a PtypString8 ends at its first NUL, so the bytes from there
    /// on are not part of the value.
    public init(bytes: Data, codePage: UInt32) {
        // Looking through the raw bytes is much faster than asking Data for each one.
        let end = bytes.withUnsafeBytes { $0.firstIndex(of: 0) }
        let bytes = end.map { bytes.prefix($0) } ?? bytes
        self.bytes = Data(bytes)
        self.codePage = codePage
        self.string = CodePages.decodeLeniently(bytes, codePage: codePage)
    }

    /// The bytes decoded with another code page, or nil if that code page can't decode them.
    public func string(codePage: UInt32) -> String? {
        return CodePages.decode(bytes, codePage: codePage)
    }

    public var description: String {
        return string
    }
}

public extension String {
    /// Decodes a PtypString: [MS-OXCDATA] 2.11.1 UTF-16LE text, ending at its first NUL character, so text from there on is
    /// not part of the value. An unpaired surrogate becomes U+FFFD rather than making the whole value unreadable.
    init(ptypString data: Data) {
        // Most text is ASCII, which is much faster to make a string from as UTF-8.
        let ascii: String? = data.withUnsafeBytes { bytes in
            withUnsafeTemporaryAllocation(of: UInt8.self, capacity: bytes.count / 2) { characters in
                let count = bytes.count / 2
                var index = 0
                while index < count {
                    let low = bytes[index * 2]
                    guard bytes[index * 2 + 1] == 0 && low < 0x80 else {
                        return nil
                    }
                    if low == 0 {
                        break
                    }

                    characters[index] = low
                    index += 1
                }

                return String(decoding: UnsafeBufferPointer(rebasing: characters[0..<index]), as: UTF8.self)
            }
        }
        if let ascii = ascii {
            self = ascii
            return
        }

        var units = [UInt16]()
        units.reserveCapacity(data.count / 2)
        data.withUnsafeBytes { bytes in
            var offset = 0
            while offset + 1 < bytes.count {
                let unit = UInt16(bytes[offset]) | UInt16(bytes[offset + 1]) << 8
                if unit == 0 {
                    break
                }

                units.append(unit)
                offset += 2
            }
        }

        self = String(decoding: units, as: UTF16.self)
    }
}
