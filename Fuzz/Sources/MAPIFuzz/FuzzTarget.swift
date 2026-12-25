import Foundation
import MAPIFuzzSupport

/// Writes the inputs the fuzzer starts from to a folder, each named after its number.
private func writeSeeds(to folder: String) throws {
    let folder = URL(fileURLWithPath: folder)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    for (index, seed) in StructureSeeds.all.enumerated() {
        try Data(seed).write(to: folder.appendingPathComponent("seed\(index)"))
    }
}

#if FUZZING
// Built with -sanitize=fuzzer and -DFUZZING: libFuzzer supplies main and calls these.

@_cdecl("LLVMFuzzerInitialize")
public func initialize(_ count: UnsafeMutableRawPointer, _ arguments: UnsafeMutableRawPointer) -> CInt {
    if let folder = ProcessInfo.processInfo.environment["WRITE_SEEDS"] {
        do {
            try writeSeeds(to: folder)
        } catch {
            fatalError("\(error)")
        }
        exit(0)
    }
    return 0
}

@_cdecl("LLVMFuzzerTestOneInput")
public func testOneInput(_ data: UnsafePointer<UInt8>, _ size: Int) -> CInt {
    func read() {
        StructureFuzzer.read([UInt8](UnsafeBufferPointer(start: data, count: size))) { fatalError($0) }
    }
    // On Apple platforms a command-line tool otherwise keeps the temporary objects Foundation makes until it ends.
    #if canImport(ObjectiveC)
    autoreleasepool(invoking: read)
    #else
    read()
    #endif
    return 0
}

#else
// Built without libFuzzer, it reads each file named on the command line as the fuzzer would, to rerun a crash.
//
//     MAPIFuzz FILE...
//     MAPIFuzz --seeds FOLDER

@main
struct Main {
    static func main() throws {
        let arguments = Array(CommandLine.arguments.dropFirst())
        if arguments.count == 2, arguments[0] == "--seeds" {
            return try writeSeeds(to: arguments[1])
        }
        for path in arguments {
            print(path)
            StructureFuzzer.read([UInt8](try Data(contentsOf: URL(fileURLWithPath: path)))) { print("    \($0)") }
        }
    }
}
#endif
