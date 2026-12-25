import DataStream
import Foundation
import MAPI
import MAPITestSupport
import WindowsDataTypes

/// A message made from an input: a list of properties, each 2 bytes for its index in `keys`, 1 for its value's type, 2 for the
/// value's size, and the value. 0xFFFF for the index starts an attachment, which the properties after it belong to.
public struct FuzzMessage: MessageWithAttachments {
    /// A property MAPI reads, and the type it asks for.
    public struct Key: Hashable, Sendable {
        public enum Name: Hashable, Sendable {
            case id(UInt16)
            case name(NamedProperty)
        }

        public let name: Name
        /// The index of the type in `types`, or nil for one that isn't there.
        public let type: Int?
    }

    /// The types the readers give values of.
    private static let types: [any Sendable.Type] = [
        Int16.self, Int32.self, Int64.self, Bool.self, Float.self, Double.self, String.self, Data.self, Date.self, GUID.self, ServerId.self,
        [Int16].self, [Int32].self, [Int64].self, [String].self, [Data].self, [Date].self, [GUID].self,
        Restriction.self, RuleAction.self
    ]

    /// Every property `readEveryProperty` asks for, in the order it first asks.
    public static let keys: [Key] = {
        let recorder = Recorder()
        recorder.readEveryProperty { _, _ in }
        return recorder.keys
    }()

    /// Has no properties, and lists those it's asked for.
    private final class Recorder: MessageStorage {
        var keys: [Key] = []
        private var found = Set<Key.Name>()

        func getProperty<T>(id: UInt16) -> T? {
            add(.id(id), T.self)
            return nil
        }

        func getProperty<T>(name: NamedProperty) -> T? {
            add(.name(name), T.self)
            return nil
        }

        private func add<T>(_ name: Key.Name, _ type: T.Type) {
            if found.insert(name).inserted {
                keys.append(Key(name: name, type: FuzzMessage.types.firstIndex { $0 == type }))
            }
        }
    }

    private var values: [Key.Name: any Sendable] = [:]
    public private(set) var readableAttachments: [FuzzMessage] = []

    private init() {}

    public init(_ input: ArraySlice<UInt8>) {
        self.init()
        var rest = input
        func take(_ count: Int) -> ArraySlice<UInt8> {
            defer { rest = rest.dropFirst(count) }
            return rest.prefix(count)
        }
        while rest.count >= 5 {
            let index = Int(Self.integer(take(2)))
            if index == 0xFFFF {
                readableAttachments.append(FuzzMessage())
                continue
            }
            let key = Self.keys[index % Self.keys.count], code = Int(take(1).first!), size = Int(Self.integer(take(2)))
            // Usually the type the property is read as, and sometimes another, as a damaged file can have.
            let type = code < 0xC0 ? key.type ?? 7 : code % Self.types.count
            guard let value = Self.value(take(size), type: type) else {
                continue
            }
            if readableAttachments.isEmpty {
                values[key.name] = value
            } else {
                readableAttachments[readableAttachments.count - 1].values[key.name] = value
            }
        }
    }

    /// The input for a message with these values, whose attachments start at the indexes in `attachments`.
    public static func input(_ values: [(key: Int, value: [UInt8])], attachments: [Int] = []) -> [UInt8] {
        var bytes: [UInt8] = []
        for (index, (key, value)) in values.enumerated() {
            if attachments.contains(index) {
                bytes += [0xFF, 0xFF]
            }
            bytes += [UInt8(truncatingIfNeeded: key), UInt8(truncatingIfNeeded: key >> 8), 0]
            bytes += [UInt8(truncatingIfNeeded: value.count), UInt8(truncatingIfNeeded: value.count >> 8)] + value
        }
        return bytes
    }

    public func getProperty<T>(id: UInt16) -> T? {
        return values[.id(id)] as? T
    }

    public func getProperty<T>(name: NamedProperty) -> T? {
        return values[.name(name)] as? T
    }

    private static func integer(_ bytes: ArraySlice<UInt8>) -> UInt64 {
        return bytes.reversed().reduce(0) { $0 << 8 | UInt64($1) }
    }

    private static func value(_ bytes: ArraySlice<UInt8>, type: Int) -> (any Sendable)? {
        func each<T>(_ size: Int, _ body: (ArraySlice<UInt8>) -> T) -> [T] {
            return stride(from: bytes.startIndex, to: bytes.endIndex, by: size).map { body(bytes[$0 ..< min($0 + size, bytes.endIndex)]) }
        }
        // Each value of a multiple-valued string or binary property, after a byte for its size.
        func parts() -> [ArraySlice<UInt8>] {
            var rest = bytes, parts: [ArraySlice<UInt8>] = []
            while let size = rest.popFirst() {
                parts.append(rest.prefix(Int(size)))
                rest = rest.dropFirst(Int(size))
            }
            return parts
        }
        func date(_ bytes: ArraySlice<UInt8>) -> Date {
            return FILETIME(rawValue: integer(bytes.prefix(8))).date
        }
        func guid(_ bytes: ArraySlice<UInt8>) -> GUID {
            let padded = [UInt8](bytes) + [UInt8](repeating: 0, count: 16)
            return GUID(UInt32(integer(padded[0 ..< 4])), UInt16(integer(padded[4 ..< 6])), UInt16(integer(padded[6 ..< 8])), [UInt8](padded[8 ..< 16]))
        }
        switch type {
        case 0: return Int16(truncatingIfNeeded: integer(bytes.prefix(2)))
        case 1: return Int32(truncatingIfNeeded: integer(bytes.prefix(4)))
        case 2: return Int64(truncatingIfNeeded: integer(bytes.prefix(8)))
        case 3: return bytes.first ?? 0 != 0
        case 4: return Float(bitPattern: UInt32(integer(bytes.prefix(4))))
        case 5: return Double(bitPattern: integer(bytes.prefix(8)))
        case 6: return String(decoding: bytes, as: UTF8.self)
        case 7: return Data(bytes)
        case 8: return date(bytes)
        case 9: return guid(bytes)
        case 10:
            var stream = DataStream([UInt8](bytes))
            return try? ServerId(dataStream: &stream)
        case 11: return each(2) { Int16(truncatingIfNeeded: integer($0)) }
        case 12: return each(4) { Int32(truncatingIfNeeded: integer($0)) }
        case 13: return each(8) { Int64(truncatingIfNeeded: integer($0)) }
        case 14: return parts().map { String(decoding: $0, as: UTF8.self) }
        case 15: return parts().map { Data($0) }
        case 16: return each(8, date)
        case 17: return each(16, guid)
        case 18:
            var stream = DataStream([UInt8](bytes))
            return try? Restriction(dataStream: &stream, standard: true)
        default:
            var stream = DataStream([UInt8](bytes))
            return try? RuleAction(dataStream: &stream, standard: true)
        }
    }
}
