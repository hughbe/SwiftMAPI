import Foundation

/// Runs `body`, then frees the temporary objects Foundation made in it. On Apple platforms a command-line tool otherwise keeps
/// them until it ends.
public func withTemporaryObjects<T>(_ body: () throws -> T) rethrows -> T {
    #if canImport(ObjectiveC)
    return try autoreleasepool(invoking: body)
    #else
    return try body()
    #endif
}

/// A random number generator that gives the same numbers for the same seed: SplitMix64.
public struct FuzzRandom: RandomNumberGenerator, Sendable {
    private var state: UInt64

    public init(seed: UInt64) {
        state = seed
    }

    /// Gives the same numbers for the same bytes. A fuzzer uses it to do slow work on a part of each input that depends only on the
    /// input, so that an input that failed fails again.
    public init(hashing bytes: Data) {
        var hash = UInt64(bytes.count)
        bytes.withUnsafeBytes { buffer in
            for offset in stride(from: 0, to: buffer.count - 7, by: 8) {
                hash = (hash ^ buffer.loadUnaligned(fromByteOffset: offset, as: UInt64.self)) &* 0x100_0000_01B3
            }
        }
        self.init(seed: hash)
    }

    /// Whether to do something that's done one time in `count`, on average.
    public mutating func isOne(in count: Int) -> Bool {
        return next(count) == 0
    }

    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    /// A number from 0 to one less than `count`.
    public mutating func next(_ count: Int) -> Int {
        return Int(next() % UInt64(count))
    }

    /// One of `elements`, which can't be empty.
    public mutating func pick<C: Collection>(_ elements: C) -> C.Element {
        return elements[elements.index(elements.startIndex, offsetBy: next(elements.count))]
    }
}

/// Random changes to the bytes of a structure, for the fuzzers of MsgReader and PstReader.
public enum FuzzChange {
    /// Values at the edges of the counts, sizes, offsets, types and IDs in a .msg file or PST.
    public static let edges: [UInt64] = [
        0, 1, 2, 3, 4, 7, 8, 0xA, 0xB, 0xD, 0x10, 0x14, 0x1E, 0x1F, 0x20, 0x40, 0x48, 0x7F, 0x80, 0xEC, 0xFF, 0x100, 0x102, 0x7FF, 0x800,
        0x1003, 0x101E, 0x101F, 0x1102, 0x1FF0, 0x1FF4, 0x1FF8, 0x2000, 0x2001, 0x7FFF, 0x8000, 0xFFFF, 0x1_0000, 0x7FFF_FFFF, 0x8000_0000,
        0xFFFF_FFFE, 0xFFFF_FFFF, 0x1_0000_0000, 0x7FFF_FFFF_FFFF_FFFF, 0x8000_0000_0000_0000, 0xFFFF_FFFF_FFFF_FFFE, 0xFFFF_FFFF_FFFF_FFFF
    ]

    /// Changes one little-endian value, usually, or swaps, copies or clears a few bytes.
    public static func change(_ bytes: UnsafeMutableBufferPointer<UInt8>, random: inout FuzzRandom) {
        guard !bytes.isEmpty else {
            return
        }

        let width = min(random.pick([1, 2, 4, 8]), bytes.count)
        // Most fields are at a multiple of 2 bytes.
        let offset = min(random.next(bytes.count) & (random.next(4) == 0 ? ~0 : ~1), bytes.count - width)
        func load(_ offset: Int) -> UInt64 {
            return (0 ..< width).reduce(0) { $0 | UInt64(bytes[offset + $1]) << (8 * UInt64($1)) }
        }
        func store(_ value: UInt64) {
            for index in 0 ..< width {
                bytes[offset + index] = UInt8(truncatingIfNeeded: value >> (8 * UInt64(index)))
            }
        }
        let other = random.next(bytes.count - width + 1)
        let run = min(1 + random.next(32), bytes.count - offset, bytes.count - other)
        switch random.next(12) {
        case 0, 1, 2: store(random.pick(edges))
        case 3, 4: store(load(offset) ^ 1 << UInt64(random.next(8 * width)))
        case 5: store(load(offset) &+ 1)
        case 6: store(load(offset) &- 1)
        case 7: store(random.next())
        case 8: store(load(other))
        case 9:
            for index in 0 ..< run {
                bytes[offset + index] = 0
            }
        case 10:
            for index in 0 ..< run {
                bytes[offset + index] = bytes[other + index]
            }
        default:
            for index in 0 ..< run {
                bytes.swapAt(offset + index, other + index)
            }
        }
    }

    /// The same for the `size` bytes at a pointer, or a change to their size. Gives the new size, which is at most `maxSize`.
    public static func change(_ data: UnsafeMutablePointer<UInt8>, size: Int, maxSize: Int, random: inout FuzzRandom) -> Int {
        guard size > 0, random.next(8) != 0 else {
            return max(0, min(maxSize, random.pick([0, size / 2, size - 1, size + 1, size + 2, size + 16])))
        }
        change(UnsafeMutableBufferPointer(start: data, count: size), random: &random)
        return size
    }
}

/// Changes a file the way a fuzzer without libFuzzer does: at random, rather than by the code earlier inputs reached. Input
/// `number` for a seed is always the same, so a failure can be made again.
public struct RandomFuzzer {
    /// Changes `size` bytes at a pointer into at most `maxSize`, and gives the new size: `LLVMFuzzerMutate`.
    public typealias Change = (_ data: UnsafeMutablePointer<UInt8>, _ size: Int, _ maxSize: Int) -> Int
    /// A custom mutator, which calls the last argument on the bytes it chooses.
    public typealias Mutate = (_ data: UnsafeMutablePointer<UInt8>, _ size: Int, _ maxSize: Int, _ seed: UInt32, _ change: @escaping Change) -> Int
    /// Puts part of the second file in the first, or gives nil if it can't.
    public typealias CrossOver = (_ data: Data, _ other: Data, _ seed: UInt32) -> Data?

    public let samples: [URL]
    private let seed: UInt64
    private let maximumSize: Int
    private let mutate: Mutate
    private let crossOver: CrossOver

    /// Fuzzes the files under `folder` with one of these extensions and at most `maximumSampleSize` bytes. A changed file has at
    /// most `maximumSize` bytes.
    public init(folder: URL, extensions: [String], maximumSampleSize: Int, maximumSize: Int, seed: UInt64, mutate: @escaping Mutate,
                crossOver: @escaping CrossOver) {
        let files = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: [.fileSizeKey])?.allObjects as? [URL] ?? []
        samples = files.filter {
            extensions.contains($0.pathExtension)
                && ((try? $0.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? .max) <= maximumSampleSize
        }.sorted { $0.path < $1.path }
        self.seed = seed
        self.maximumSize = maximumSize
        self.mutate = mutate
        self.crossOver = crossOver
    }

    /// The random source that the mutator's closure shares with `input`.
    private final class Source {
        var random: FuzzRandom
        init(_ random: FuzzRandom) { self.random = random }
    }

    /// A changed file, and the sample it was made from.
    public func input(_ number: UInt64) throws -> (data: Data, sample: URL) {
        let source = Source(FuzzRandom(seed: seed &* 0x9E37_79B9_7F4A_7C15 ^ number))
        guard !samples.isEmpty else {
            throw CocoaError(.fileNoSuchFile)
        }
        let sample = source.random.pick(samples)
        var data = try Data(contentsOf: sample)
        if source.random.next(8) == 0 {
            let other = try Data(contentsOf: source.random.pick(samples))
            if let crossed = crossOver(data, other, UInt32(truncatingIfNeeded: source.random.next())), crossed.count <= maximumSize {
                data = crossed
            }
        }
        var size = data.count
        let maximumSize = max(self.maximumSize, size)
        var bytes = [UInt8](data)
        bytes.append(contentsOf: repeatElement(0, count: maximumSize - size))
        // Most inputs have one change, and some up to four.
        for _ in 0 ..< (source.random.next(10) < 6 ? 1 : 2 + source.random.next(3)) {
            let seed = UInt32(truncatingIfNeeded: source.random.next())
            size = bytes.withUnsafeMutableBufferPointer {
                mutate($0.baseAddress!, size, maximumSize, seed) { FuzzChange.change($0, size: $1, maxSize: $2, random: &source.random) }
            }
        }
        return (Data(bytes.prefix(size)), sample)
    }
}

#if os(macOS) || os(Linux)
/// The command line of a fuzzer built without libFuzzer. With `--random` it fuzzes by itself. Otherwise it reads each file named
/// as the fuzzer would, to rerun a crash.
///
///     FUZZER FILE...
///     FUZZER --random FOLDER SECONDS SEED ARTIFACTS
public struct FuzzCommand {
    /// Reads an input, and calls the closure with each rule it breaks.
    public typealias Read = (_ data: Data, _ fail: (String) -> Void) -> Void

    private let read: Read
    private let fuzzer: (_ folder: URL, _ seed: UInt64) -> RandomFuzzer
    /// How long an input can take before it counts as a hang.
    private let timeout: UInt32

    public init(timeout: UInt32 = 60, read: @escaping Read, fuzzer: @escaping (_ folder: URL, _ seed: UInt64) -> RandomFuzzer) {
        self.timeout = timeout
        self.read = read
        self.fuzzer = fuzzer
    }

    public func run(_ arguments: [String] = Array(CommandLine.arguments.dropFirst())) throws {
        if arguments.count == 5, arguments[0] == "--random", let seconds = Double(arguments[2]), let seed = UInt64(arguments[3]) {
            try fuzz(fuzzer(URL(fileURLWithPath: arguments[1]), seed), seconds: seconds, arguments: arguments,
                     artifacts: URL(fileURLWithPath: arguments[4]))
        } else if arguments.count == 5, arguments[0] == "--child", let seconds = Double(arguments[2]), let seed = UInt64(arguments[3]),
                  let first = UInt64(arguments[4]) {
            try read(fuzzer(URL(fileURLWithPath: arguments[1]), seed), from: first, seconds: seconds)
        } else {
            for path in arguments {
                print(path)
                try withTemporaryObjects {
                    read(try Data(contentsOf: URL(fileURLWithPath: path))) { print("    \($0)") }
                }
            }
        }
    }

    /// Prints a line and writes it out at once, so that the lines before a crash aren't lost.
    private func report(_ line: String) {
        print(line)
        fflush(nil)
    }

    /// The child: reads inputs one after another. It prints each one's number first, so that its parent knows which one a crash
    /// was in, and then each rule the input breaks.
    private func read(_ fuzzer: RandomFuzzer, from first: UInt64, seconds: Double) throws {
        let end = Date().addingTimeInterval(seconds)
        var number = first
        while Date() < end {
            report("\(number)")
            alarm(timeout)
            try withTemporaryObjects {
                read(try fuzzer.input(number).data) { report("! \($0)") }
            }
            number += 1
        }
    }

    /// Runs children until the time is up, and writes each input that crashes, hangs or breaks a rule to `artifacts`.
    private func fuzz(_ fuzzer: RandomFuzzer, seconds: Double, arguments: [String], artifacts: URL) throws {
        try FileManager.default.createDirectory(at: artifacts, withIntermediateDirectories: true)
        let end = Date().addingTimeInterval(seconds)
        var next: UInt64 = 0
        var failures: [String: (count: Int, example: String)] = [:]
        func fail(_ what: String, input number: UInt64) throws {
            // The same failure in two objects or files is counted once.
            let kind = what.replacingOccurrences(of: "[0-9a-f]*[0-9][0-9a-f]*", with: "N", options: .regularExpression)
            if let found = failures[kind] {
                failures[kind] = (found.count + 1, found.example)
                return
            }
            let (data, sample) = try fuzzer.input(number)
            let name = "seed\(arguments[3])-\(number).\(sample.pathExtension)"
            try data.write(to: artifacts.appendingPathComponent(name))
            failures[kind] = (1, name)
            report("\(name), from \(sample.lastPathComponent): \(what)")
        }
        while end.timeIntervalSinceNow > 0 {
            let child = Process()
            child.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
            child.arguments = ["--child", arguments[1], "\(end.timeIntervalSinceNow)", arguments[3], "\(next)"]
            let output = Pipe(), errors = Pipe()
            child.standardOutput = output
            child.standardError = errors
            try child.run()
            var number = next
            var rest = Data()
            while case let chunk = withTemporaryObjects({ output.fileHandleForReading.availableData }), !chunk.isEmpty {
                rest.append(chunk)
                while let newline = rest.firstIndex(of: 0x0A) {
                    let line = String(decoding: rest[rest.startIndex ..< newline], as: UTF8.self)
                    rest = Data(rest[(newline + 1)...])
                    if line.hasPrefix("! ") {
                        try fail(String(line.dropFirst(2)), input: number)
                    } else if let started = UInt64(line) {
                        number = started
                    }
                }
            }
            let message = String(decoding: errors.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
            child.waitUntilExit()
            next = number + 1
            if child.terminationReason == .uncaughtSignal {
                let reason = message.split(separator: "\n").first { $0.contains("rror:") }.map(String.init) ?? "signal \(child.terminationStatus)"
                try fail(child.terminationStatus == SIGALRM ? "hang: over \(timeout) seconds" : "crash: \(reason)", input: number)
            }
        }
        print("\(next) inputs, \(failures.count) kinds of failure")
        for (kind, found) in failures.sorted(by: { $0.value.count > $1.value.count }) {
            print("\(found.count)  \(kind)  (\(found.example))")
        }
        if !failures.isEmpty {
            exit(1)
        }
    }
}
#endif
