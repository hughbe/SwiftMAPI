# Fuzzing MAPI

This package fuzzes the structures, bodies and properties that MsgReader and PstReader give to MAPI, with [libFuzzer](https://llvm.org/docs/LibFuzzer.html) and AddressSanitizer. An input is one structure, body or message rather than a whole file, so the fuzzer tries hundreds a second.

The first byte of an input says what the rest is:

| Kind | What is read |
|---|---|
| Structure | One of the parsers in [StructureParser.swift](../Sources/MAPITestSupport/StructureParser.swift), with its size and other arguments taken from the input |
| Message | A message and its attachments, with a value for each property the input names. Every property MAPI has is read from them, then the bodies, the images they refer to, and any S/MIME content |
| Compressed RTF | The contents of a `PidTagRtfCompressed` value, for which the header and CRC are made, or a whole value |
| RTF | The HTML or text in an RTF body |
| MIME, CMS | A MIME message, or a CMS message or certificate |
| Text | Text in each code page, and header fields, URLs and UUEncoded files |

Errors are expected. The fuzzer reports crashes, hangs, leaks and memory errors. It also reports an EntryID that isn't the same after it's written and read again, and a structure that reads past the end of its data.

## Running it

libFuzzer needs a Swift that Xcode doesn't include. On Linux, Swift has it. On macOS, install a toolchain from [swift.org](https://www.swift.org/install/macos/) and select it with `TOOLCHAINS`. Then run the fuzzer for ten minutes, with four fuzzers at once:

```bash
Fuzz/fuzz.sh -jobs=4 -workers=4 -max_total_time=600
```

The seeds in [StructureSeeds.swift](Sources/MAPIFuzzSupport/StructureSeeds.swift) are the examples in the specifications, and small bodies and messages made there. Inputs that reach new code are kept in `Fuzz/corpus`, and the next run starts from them too. Set `CORPUS` to keep them in another folder.

An input that fails is written to `Fuzz/artifacts`, and the script then fails. To read one the way the fuzzer does, without libFuzzer:

```bash
swift run --package-path Fuzz MAPIFuzz Fuzz/artifacts/crash-…
```

`swift test --package-path Fuzz` checks that the seeds are read and break none of the rules above.

## In CI

The [Fuzz workflow](../.github/workflows/fuzz.yml) runs on Linux for 5 minutes on each push and pull request, and for an hour each night. The nightly run starts from the inputs the earlier ones kept. If it fails, the inputs that failed are uploaded as the `fuzz-artifacts` artifact.

## New properties

`readEveryProperty` in [EveryProperty.swift](../Sources/MAPITestSupport/EveryProperty.swift) is generated from the properties in `Sources/MAPI`. A test fails if one is missing. To generate it again:

```bash
python3 Scripts/generate-every-property.py Sources/MAPI Sources/MAPITestSupport/EveryProperty.swift
```
