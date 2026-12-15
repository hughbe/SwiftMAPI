//
//  PropertyTypeTests.swift
//
//
//  A typed accessor such as `messageSize` asks its store for a value of one Swift type, and a store gives a value only as
//  the type its property type decodes to: a PtypInteger32 is an Int32, so asking for a UInt64 gets nil, always, with no
//  error. This test reads the sources and checks every accessor against [MS-OXPROPS]: for each `getProperty` call, the
//  property's data type (from the "Data type:" lines MAPI keeps for every property, or the accessor's own documentation)
//  and the Swift type asked for. An accessor passes if any of its reads can succeed.
//

import Foundation
import XCTest

final class PropertyTypeTests: XCTestCase {
    /// [MS-OXCDATA] 2.11.1 property types, and the Swift type a store gives each, as MsgReader's `Value.anyValue` does.
    private static let swiftType: [String: String] = [
        "PtypInteger16": "Int16", "PtypInteger32": "Int32", "PtypFloating32": "Float", "PtypFloating64": "Double",
        "PtypCurrency": "Double", "PtypFloatingTime": "Date", "PtypErrorCode": "UInt32", "PtypBoolean": "Bool",
        "PtypObject": "Data", "PtypEmbeddedTable": "Data", "PtypInteger64": "Int64", "PtypString8": "String",
        "PtypString": "String", "PtypTime": "Date", "PtypGuid": "GUID", "PtypServerId": "ServerId",
        "PtypRestriction": "Restriction", "PtypRuleAction": "RuleAction", "PtypBinary": "Data",
        "PtypMultipleInteger16": "[Int16]", "PtypMultipleInteger32": "[Int32]", "PtypMultipleFloating32": "[Float]",
        "PtypMultipleFloating64": "[Double]", "PtypMultipleCurrency": "[Double]", "PtypMultipleFloatingTime": "[Date]",
        "PtypMultipleInteger64": "[Int64]", "PtypMultipleString8": "[String]", "PtypMultipleString": "[String]",
        "PtypMultipleTime": "[Date]", "PtypMultipleGuid": "[GUID]", "PtypMultipleBinary": "[Data]",
    ]

    /// MAPI's names for property types, used in the documentation of properties [MS-OXPROPS] doesn't cover.
    private static let mapiTypeNames: [String: String] = [
        "PT_LONG": "PtypInteger32", "PT_I4": "PtypInteger32", "PT_BOOLEAN": "PtypBoolean", "PT_UNICODE": "PtypString",
        "PT_TSTRING": "PtypString", "PT_STRING8": "PtypString8", "PT_BINARY": "PtypBinary", "PT_SYSTIME": "PtypTime",
        "PT_I8": "PtypInteger64", "PT_LONGLONG": "PtypInteger64", "PT_SHORT": "PtypInteger16", "PT_I2": "PtypInteger16",
        "PT_DOUBLE": "PtypFloating64", "PT_CLSID": "PtypGuid", "PT_GUID": "PtypGuid", "PT_OBJECT": "PtypObject",
        "PT_ERROR": "PtypErrorCode", "PT_MV_LONG": "PtypMultipleInteger32", "PT_MV_UNICODE": "PtypMultipleString",
        "PT_MV_BINARY": "PtypMultipleBinary",
    ]

    /// Accessors that differ from the documented type on purpose.
    private static let exceptions: [String: String] = [
        // [MS-PST] 2.4.4.5.1 says PtypInteger32, but PSTs written by Outlook store a 16-byte binary value.
        "replItemId": "PtypBinary in real PSTs",
        // 0x6638 is PidTagSerializedReplidGuidMap (PtypBinary) and PR_FOLDER_CHILD_COUNT (PT_LONG): this reads the latter.
        "folderChildCount": "PR_FOLDER_CHILD_COUNT is PT_LONG",
    ]

    /// Accessors of properties that neither [MS-OXPROPS] nor any documentation here gives a type for. A new accessor must
    /// document its property's type rather than join this list.
    private static let undocumented: Set<String> = [
        "services", "rpcOverHttpFlags", "senderSid", "reportSid", "creatorSid", "receivedBySid", "originatorSid",
        "readReceiptSid", "lastModifierSid", "originalSenderSid", "originalAuthorSid", "reportDestinationSid",
        "sentRepresentingSid", "receivedRepresentingSid", "creatorFlag", "modifierFlag", "designInProgress",
        "secureOrigination", "publishInAddressBook", "inTransitMessageCorrelator", "nickName", "newNickName",
        "dropDownDisplayName", "nickNameWeight",
    ]

    private struct Call {
        let file: String
        let line: Int
        let kind: String
        let reference: String
        let requested: String?
        let accessorTypes: Set<String>
    }

    private static var sources: URL {
        return URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/MAPI")
    }

    private static func matches(_ pattern: String, in text: String) -> [[String]] {
        let expression = try! NSRegularExpression(pattern: pattern)
        return expression.matches(in: text, range: NSRange(text.startIndex..., in: text)).map { match in
            (0..<match.numberOfRanges).map { index in
                Range(match.range(at: index), in: text).map { String(text[$0]) } ?? ""
            }
        }
    }

    private static func types(in text: String) -> Set<String> {
        var found = Set(matches(#"\b(Ptyp[A-Za-z0-9]+)"#, in: text).map { $0[1] })
        found.formUnion(matches(#"\b(PT_[A-Z0-9_]+)"#, in: text).compactMap { mapiTypeNames[$0[1]] })
        return found.filter { swiftType[$0] != nil }
    }

    /// Name -> data types, from the doc comment above each declaration matching `declaration`.
    private static func documentedTypes(_ file: String, declaration: String) throws -> [String: Set<String>] {
        let lines = try String(contentsOf: sources.appendingPathComponent(file), encoding: .utf8).components(separatedBy: "\n")
        var result: [String: Set<String>] = [:]
        var documentation: [String] = []
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("///") {
                documentation.append(trimmed)
                continue
            }
            if let name = matches(declaration, in: trimmed).first?[1] {
                result[name] = types(in: documentation.joined(separator: " "))
            }
            if !trimmed.isEmpty {
                documentation = []
            }
        }
        return result
    }

    /// The Swift type a `getProperty` call on `lines[index]` asks for.
    private static func requestedType(_ lines: [String], _ index: Int) -> String? {
        let line = lines[index]
        if let type = matches(#"(?:let|var)\s+\w+\s*:\s*([^=]+?)\s*=\s*(?:try\??\s*)?getProperty\("#, in: line).first?[1] {
            return type.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "?", with: "")
        }
        if let type = matches(#"getProperty\([^)]*\)\s*as\s+([^\s)?]+)"#, in: line).first?[1] {
            return type
        }
        if line.contains("return getProperty(") || line.trimmingCharacters(in: .whitespaces).hasPrefix("getProperty(") {
            for previous in stride(from: index, through: max(0, index - 12), by: -1) {
                if let type = matches(#"\bvar\s+`?\w+`?\s*:\s*(.+?)\s*\{"#, in: lines[previous]).first?[1]
                    ?? matches(#"func\s+\w+\([^)]*\)\s*->\s*(.+?)\s*\{"#, in: lines[previous]).first?[1] {
                    return type.replacingOccurrences(of: "?", with: "")
                }
            }
        }
        return nil
    }

    /// Every `getProperty` call in the sources, by the accessor it's in.
    private static func calls() throws -> [String: [Call]] {
        var result: [String: [Call]] = [:]
        let skipped: Set<String> = ["PropertyId.swift", "NamedProperty+KnownProperties.swift", "PstPropertyId.swift", "MessageStorage.swift"]
        guard let enumerator = FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil) else {
            return result
        }
        for case let url as URL in enumerator where url.pathExtension == "swift" && !skipped.contains(url.lastPathComponent) {
            let lines = try String(contentsOf: url, encoding: .utf8).components(separatedBy: "\n")
            for (index, line) in lines.enumerated() {
                for match in matches(#"getProperty\((id|name):\s*(PstPropertyId\.|NamedProperty\.|\.)?(\w+)"#, in: line) {
                    var accessor = "?"
                    var start = index
                    for previous in stride(from: index, through: max(0, index - 15), by: -1) {
                        if let name = matches(#"\bvar\s+`?(\w+)`?\s*:"#, in: lines[previous]).first?[1]
                            ?? matches(#"\bfunc\s+(\w+)\("#, in: lines[previous]).first?[1] {
                            accessor = name
                            start = previous
                            break
                        }
                    }
                    var documentation: [String] = []
                    var previous = start - 1
                    while previous >= 0, lines[previous].trimmingCharacters(in: .whitespaces).hasPrefix("///") {
                        documentation.append(lines[previous])
                        previous -= 1
                    }
                    let kind = match[2] == "PstPropertyId." ? "pst" : match[1]
                    result[accessor, default: []].append(Call(file: url.lastPathComponent, line: index + 1, kind: kind, reference: match[3],
                                                              requested: requestedType(lines, index),
                                                              accessorTypes: types(in: documentation.joined(separator: " "))))
                }
            }
        }
        return result
    }

    func testEveryAccessorAsksForItsPropertysType() throws {
        let tables = [
            "id": try Self.documentedTypes("MS-OXPROPS/PropertyId.swift", declaration: #"^case (\w+)\s*="#),
            "name": try Self.documentedTypes("MS-OXPROPS/NamedProperty+KnownProperties.swift", declaration: #"static let (\w+)\s*="#),
            "pst": try Self.documentedTypes("MS-PST/PstPropertyId.swift", declaration: #"^case (\w+)\s*="#),
        ]
        XCTAssertGreaterThan(tables["id"]!.count, 1_000)
        XCTAssertGreaterThan(tables["name"]!.count, 400)

        var checked = 0
        var undocumented: Set<String> = []
        for (accessor, calls) in try Self.calls() {
            var anyMatches = false
            var anyKnown = false
            var mismatches: [String] = []
            for call in calls {
                var documented = tables[call.kind]?[call.reference] ?? []
                if documented.isEmpty {
                    documented = call.accessorTypes
                }
                guard !documented.isEmpty, let requested = call.requested else {
                    continue
                }

                anyKnown = true
                let allowed = Set(documented.compactMap { Self.swiftType[$0] })
                // A string's bytes can be asked for as Data.
                if allowed.contains(requested) || (requested == "Data" && allowed.contains("String")) {
                    anyMatches = true
                } else {
                    mismatches.append("\(call.file):\(call.line) asks for \(requested), but \(call.reference) is \(documented.sorted().joined(separator: " or "))")
                }
            }

            if !anyKnown {
                undocumented.insert(accessor)
            } else if anyMatches || Self.exceptions[accessor] != nil {
                checked += 1
            } else {
                XCTFail("\(accessor) can never return a value: " + mismatches.joined(separator: "; "))
            }
        }

        XCTAssertGreaterThan(checked, 1_000)
        XCTAssertEqual([], undocumented.subtracting(Self.undocumented).sorted(),
                       "These accessors read properties with no documented type: document each property's type.")
    }
}
