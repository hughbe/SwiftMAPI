# Generates Sources/MAPI/MS-OXPROPS/CanonicalNames.swift from the documentation of PropertyId and NamedProperty+KnownProperties:
#   python3 Scripts/generate-canonical-names.py Sources/MAPI Sources/MAPI/MS-OXPROPS/CanonicalNames.swift
import re, sys
root = sys.argv[1]

def blocks(path, pattern):
    """Each declaration with the doc comment above it."""
    src = open(path).read()
    for m in re.finditer(pattern, src, re.M):
        # The doc comment is the "///" lines directly above the declaration.
        lines = src[:m.start()].split("\n")[:-1]
        doc = []
        while lines and lines[-1].strip().startswith("///"):
            doc.insert(0, lines.pop())
        names = re.findall(r'/// Canonical name: (\w+)', "\n".join(doc))
        # Properties from the Outlook MAPI reference, rather than [MS-OXPROPS], start with their canonical name:
        # "/// PidLidRemoteEntryId Canonical Property".
        first = re.match(r'\s*/// (Pid(?:Tag|Lid|Name)\w+)\b', doc[0]) if doc else None
        if not names and first:
            names = [first.group(1)]
        yield m, names

def derived(swift):
    for prefix, pid in (("lid", "PidLid"), ("name", "PidName"), ("tag", "PidTag")):
        if swift.startswith(prefix) and swift[len(prefix):len(prefix)+1].isupper():
            return pid + swift[len(prefix):]
    return swift

named = []
for m, names in blocks(root + "/MS-OXPROPS/NamedProperty+KnownProperties.swift", r'^    static let (\w+) = NamedProperty\('):
    if names:
        named.append((m.group(1), names[0]))

ids = []
for m, names in blocks(root + "/MS-OXPROPS/PropertyId.swift", r'^    case (\w+) = 0x[0-9A-Fa-f]+'):
    case = m.group(1)
    if case.startswith("unknown"):
        continue
    if names:
        ids.append((case, names[0]))

out = ["//", "//  CanonicalNames.swift", "//", "//  Generated from the [MS-OXPROPS] canonical names in the documentation of PropertyId and NamedProperty's",
       "//  known properties, by Scripts/generate-canonical-names.py.", "//", "",
       "public extension PropertyId {",
       "    /// [MS-OXPROPS] The property's canonical name, such as \"PidTagSubject\": the name the specifications use. For an ID",
       "    /// [MS-OXPROPS] gives more than one property, the first. Nil for properties with no documented name, such as PR_SECURITY.",
       "    var canonicalName: String? {",
       "        switch self {"]
out += [f'        case .{c}: return "{n}"' for c, n in ids]
out += ["        default: return nil", "        }", "    }", "}", "",
        "public extension NamedProperty {",
        "    /// [MS-OXPROPS] The property's canonical name, such as \"PidLidAppointmentRecur\", or nil if it has no documented name.",
        "    var canonicalName: String? {",
        "        return NamedProperty.canonicalNames[self]",
        "    }", "",
        "    /// Every named property SwiftMAPI knows that has a documented canonical name, with the name.",
        "    static let canonicalNames: [NamedProperty: String] = Dictionary(knownProperties, uniquingKeysWith: { first, _ in first })", "",
        "    private static let knownProperties: [(NamedProperty, String)] = ["]
out += [f'        (.{s}, "{n}"),' for s, n in named]
out += ["    ]", "}", ""]
open(sys.argv[2], "w").write("\n".join(out))
print(len(ids), len(named), sum(1 for c, n in ids if n.startswith("PidTag")))
