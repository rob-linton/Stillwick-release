import Darwin
import Foundation

/// Confined to a utility queue. No socket, HTTP service or per-frame work.
final class LanguagePipe {
    struct Reply: Decodable {
        let id: Int
        let phase: String
        let stage: String?
        let input, output, tenthsPerSecond, milliseconds, memoryMB: Int
        let activeMB: Int?
        let choice: Int?
        let aim: MindAim?
        let line: String?
        let stress: [[Int]]?
        let argument: PolicyArgument?

        func reading(model: String) -> LanguageReading {
            LanguageReading(model: model, phase: phase, input: input, output: output,
                            tenthsPerSecond: tenthsPerSecond, milliseconds: milliseconds,
                            memoryMB: memoryMB, activeMB: activeMB)
        }
    }
    enum Failure: Error { case interrupted, invalid }
    private let process = Process()
    private let request = Pipe()
    private let response = Pipe()
    private var buffer = Data()

    init(_ model: LanguageModel) throws {
        process.executableURL = model.python
        process.arguments = ["-I", "-u", model.script.path, model.weights.path]
        process.environment = ["HOME": NSHomeDirectory(), "LANG": "en_US.UTF-8", "PATH": "/usr/bin:/bin"]
        process.standardInput = request
        process.standardOutput = response
        process.standardError = FileHandle.nullDevice
        guard fcntl(request.fileHandleForWriting.fileDescriptor, F_SETNOSIGPIPE, 1) != -1 else { throw Failure.invalid }
        try process.run()
    }

    deinit {
        try? request.fileHandleForWriting.close()
        if process.isRunning { process.terminate() }
    }

    func send(_ data: Data) throws {
        guard data.count < 98_304 else { throw Failure.invalid }
        try request.fileHandleForWriting.write(contentsOf: data + [10])
    }

    func next(id: Int, deadline: Double, active: () -> Bool) throws -> Reply {
        let fd = response.fileHandleForReading.fileDescriptor
        while active(), ProcessInfo.processInfo.systemUptime < deadline {
            if let end = buffer.firstIndex(of: 10) {
                guard buffer.distance(from: buffer.startIndex, to: end) <= 2048 else { throw Failure.invalid }
                let row = try JSONDecoder().decode(Reply.self, from: buffer[..<end])
                guard row.id == id else { throw Failure.invalid }
                buffer.removeSubrange(...end)
                return row
            }
            guard buffer.count <= 2048 else { throw Failure.invalid }
            var descriptor = pollfd(fd: fd, events: Int16(POLLIN), revents: 0)
            let status = poll(&descriptor, 1, 50)
            if status == 0 || (status < 0 && errno == EINTR) { continue }
            guard status > 0 else { throw Failure.interrupted }
            var bytes = [UInt8](repeating: 0, count: 2048)
            let length = Darwin.read(fd, &bytes, bytes.count)
            guard length > 0 else { throw Failure.interrupted }
            buffer.append(contentsOf: bytes.prefix(length))
        }
        throw Failure.interrupted
    }
}
