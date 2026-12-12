# SwiftMAPI

Swift definitions for structures, enumerations and functions defined in [MS-OXPROTO](https://docs.microsoft.com/en-us/openspecs/exchange_server_protocols/ms-oxproto/734ab967-e43e-425b-abe1-974af56c0283) and other parts of the MAPI ecosystem.

## Example Usage

Add the following line to your project's SwiftPM dependencies:
```swift
.package(name: "MAPI", url: "https://github.com/hughbe/SwiftMAPI", from: "2.0.0")
```

```swift
import MAPI
```

`MAPITestSupport` is a separate library for tests. It generates XCTest assertions from parsed values; don't link it into apps.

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
