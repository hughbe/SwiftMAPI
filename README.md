# SwiftMAPI

Swift definitions for structures, enumerations and functions defined in [MS-OXPROTO](https://docs.microsoft.com/en-us/openspecs/exchange_server_protocols/ms-oxproto/734ab967-e43e-425b-abe1-974af56c0283) and other parts of the MAPI ecosystem.

## Example Usage

Add the following line to your project's SwiftPM dependencies:
```swift
.package(name: "MAPI", url: "https://github.com/hughbe/SwiftMAPI", from: "2.4.0")
```

```swift
import MAPI
```

### Message bodies

Any `MessageStorage`, such as a message from MsgReader or PstReader, can read its body. A message can store it as plain text, HTML and compressed RTF, and `bestBody` picks the one most like the original message, by [MS-OXBBODY]'s Best Body Algorithm:

```swift
switch message.bestBody {
case .html(let html)?:
    print(html)
case .text(let text)?:
    print(text)
case .rtf(let rtf)?:
    print(rtf.count, "bytes of RTF")
case nil:
    print("No body")
}
```

Outlook usually stores an HTML message's body only as compressed RTF that encapsulates the HTML ([MS-OXRTFEX]), and sometimes a plain text message's too. `bestBody` gives the HTML or text that such RTF was made from, so `.rtf` is only RTF that was written as RTF. Each format can also be read on its own:

```swift
message.htmlBody          // PidTagBodyHtml, or else the HTML its RTF body encapsulates
message.textBody          // PidTagBody, or else the plain text its RTF body was made from
message.rtfBody           // PidTagRtfCompressed, decompressed
message.rtfEncapsulation  // .html or .text if the RTF was made from either
message.bestBodyFormat    // .plainText, .rtf or .html: the format MS-OXBBODY picks, before reading it
```

`bodyHtml` and `body` are the stored properties alone, so `bodyHtml` is nil for most HTML messages while `htmlBody` has the HTML. Decompression and extraction come from [CompressedRtf](https://github.com/hughbe/CompressedRtf).

MS-OXBBODY is written for a server, which can give a body format the message doesn't store, so here a body is found if the message stores it, with two exceptions. Both are for HTML messages as Outlook 2003 and later store them in PST files, with PidTagRtfInSync FALSE, which the table would otherwise make plain text: HTML is found if the RTF body encapsulates it, as a server would give it as PidTagHtml; and a message with plain text and HTML but no RTF is HTML. `bestBody` is nil for an "IPM.Note.SMIME" message, whose content is encrypted in an attachment (MS-OXBBODY 2.1.3.3). If the best body can't be read, such as damaged RTF, it's the first of the others that can be: HTML, then plain text, then RTF.

### Inline images and signed messages

A message whose attachments can be read, such as a message from MsgReader or PstReader, conforms to `MessageWithAttachments`, which gives it three more ways to read it:

```swift
// [RFC 2392] The attachment an HTML body shows with <img src="cid:...">, by its PidTagAttachContentId.
let image = message.attachment(contentId: "cid:image001.png@01D2951D.C5191030")

// [RFC 2557] The attachment any "src" in the HTML refers to: a "cid:" URL, or a URL that is the attachment's
// PidTagAttachContentLocation, resolved against PidTagAttachContentBase and the message's PidTagBodyContentLocation.
let other = message.attachment(url: "1.jpg")

// [MS-OXOSMIME] How the message is signed or encrypted, from the MIME content Outlook keeps in its attachment.
switch message.security {
case .clearSigned(let mime)?:      // multipart/signed: mime.textBody, mime.htmlBody, mime.attachments
    print(mime.textBody ?? "")
case .opaqueSigned(let opaque)?:   // CMS SignedData: opaque.content, opaque.signedData.certificates
    print(opaque.content?.htmlBody ?? "")
case .encrypted(let cms)?:         // CMS EnvelopedData, which only the recipient can decrypt
    print(cms.count)
case .unknown(let data)?:
    print(data.count)
case nil:
    break
}
```

A Content-ID matches exactly first, then ignoring case. Signatures are not verified. The MIME and CMS reading comes from [MimeReader](https://github.com/hughbe/MimeReader).

To conform, a type gives `readableAttachments`: its attachments, each able to read every property it stores.

### 8-bit text

A PtypString8 value is a `String8`: its text, its bytes as stored (up to the first NUL) and the code page it was decoded with. `string(codePage:)` decodes the bytes again with another code page, for a file that names the wrong one. MsgReader and TnefReader give PtypString8 values as `String8`, and so does `PropertyValue`, whose buffers name no code page and so use Windows-1252. `String8.isSupported(codePage:)` says whether a code page can decode PtypString8 values (UTF-16 and UTF-32 can't), and `String(ptypString:)` decodes a PtypString's UTF-16LE bytes up to its NUL.

All text is decoded with [CodePages](https://github.com/hughbe/CodePages), the same way on every platform.

`MAPITestSupport` is a separate library for tests. It generates XCTest assertions from parsed values; don't link it into apps.

## Upgrading to 2.6.2

- `PropertyValue.Value.string8` holds a `String8` and `multipleString8` holds `[String8]`, where they held `String` and `[String]`. Use `.string` for the text.
- `PidTagInternetCodepage` and the body accessors decode with CodePages, so text decodes the same way on Linux as on Apple platforms.

## Upgrading to 2.5

2.5.0 adds `MessageWithAttachments`, with `attachment(contentId:)`, `attachment(url:baseURL:)` and `security`, and `MessageSecurity`, moved from MsgReader so that PstReader has them too. SwiftMAPI now depends on [MimeReader](https://github.com/hughbe/MimeReader). Nothing else changes.

## Upgrading to 2.1

2.1.0 makes integer properties signed, as [MS-OXCDATA](https://learn.microsoft.com/en-us/openspecs/exchange_server_protocols/ms-oxcdata/0c77892e-288e-435a-9c49-be1c20c7afdb) 2.11.1 defines PtypInteger16, PtypInteger32 and PtypInteger64.

- Raw values are `Int16`, `Int32` and `Int64`, and their lists `[Int16]`, `[Int32]` and `[Int64]`. A `MessageStorage` implementation must return these types for its integer properties, or the accessors return nil. PtypErrorCode values stay `UInt32`.
- Accessors that return a number return the signed type, such as `messageSize: Int32?` and `replChangenum: Int64?`.
- The enumerations and flag sets that integer properties hold are backed by the property's type: `Int32` (such as `MessageFlags`, `RecipientType` and `BusyStatus`) or `Int16` (`Gender`, `OldRecurrenceType`). Their `rawValue` is the property's value, and `MessagePriority.notUrgent` and `JunkThreshold.noSpamFiltering` are -1, as the specs define them. A flag in the top bit is `Int32(bitPattern: 0x80000000)`.
- Descriptions print integers in decimal, so negative values show as negative numbers.
- `MAPITestSupport` writes signed literals.
- Property 0x1000 and other IDs below 0x8000 that MS-PST also uses for its named-property map are named by their MS-OXPROPS names (`tagBody`, not `tagNameidBucketBase`).

## Upgrading from 1.x

2.0.0 fixes many values that 1.x parsed wrongly or not at all, checked against the Microsoft Open Specifications. Some fixes change public types.

**Values that change**
- Dates stored as minutes since 1601 (recurrences, exceptions, free/busy) were about 738 years late. `Date(minutesSince1601:)` is now public.
- Floating-time values (`Date(floatingTime:)`) were always nil.
- Currency values are signed: `Double(currency:)` takes an `Int64`.
- Weekday bits in `PatternTypeSpecificWeek` and `PatternTypeSpecificMonthNth` were reversed.
- Global counters (`globalCounter` on `FolderID`, `MessageID`, `CN`, `GID`, `LongTermID`, `FolderEntryID` and `MessageEntryID`) were byte-reversed.
- Conversation index dates were wrong, and `ResponseLevel.random` is now the full byte.
- `FieldInfo.TextFormat`, `FieldInfo.LabelFormat`, `ActionBlock.Flavor` and `DistributionListStream.Flags` had the wrong bit values.
- Property descriptions are sorted by property ID.
- Times keep their fractions of a second (WindowsDataTypes 1.1.0's `FILETIME.date` fix).

**Type changes**
- Accessors that always returned nil because they asked for the wrong type, such as `hasNamedProperties` (now `Bool`), `oldWhenStartWhole` and `oldWhenEndWhole` (now `Date`), `lastPrinted` (now `Date`) and `appointmentLastSequence` (now `UInt32`).
- `ruleCondition` returns `Restriction?` and `ruleActions` returns `RuleAction?`. A PtypRuleAction value is one `RuleAction`, which holds the count of its action blocks; `PropertyValue` returns `RuleAction` for it too.
- `GlobalObjectId.x` is `UInt64`, and `GlobalObjectId.year` is new.
- `TZRule` and `TimeZoneStruct` biases are `Int32`.
- `VoteOption.id` is `UInt32`.
- `SearchFolderDefinition.skipBlock1`, `skipBlock2` and `skipBlock3` are `[UInt8]`.
- `PropertyId` raw values fixed: `tagDepth`, `tagProviderDisplay`, `tagProviderUid`, `tagRecipientNumberForAdvice`.
- The test-code generator (`TestDumpExtensions`) moved to `MAPITestSupport`.

**Additions**
- `NNTPNewsgroupFolderEntryID`, `ENTRYID.init(dataStream:size:)`, `OneOffEntryFlags.noLookup`.
