import Darwin
import Foundation

/// One handoff, bound to the requesting presentation. Both version fields
/// are decoded from the file so a missing field fails closed on upgrade.
struct SceneEnvelope: Codable, Equatable {
    static let lifetime: TimeInterval = 1.8
    private static let currentSchema = 1, currentArtwork = 17
    private let schema, artwork: Int
    let ticket: UUID
    let issued: TimeInterval
    let streets: District
    let state: VillageState
    let overlays: SaverOverlays?

    init(ticket: UUID, issued: TimeInterval, streets: District, state: VillageState, overlays: SaverOverlays? = nil) {
        schema = Self.currentSchema
        artwork = Self.currentArtwork
        self.ticket = ticket
        self.issued = issued
        self.streets = streets
        self.state = state
        self.overlays = overlays
    }

    fileprivate var valid: Bool {
        schema == Self.currentSchema && artwork == Self.currentArtwork
            && issued.isFinite && issued >= 0 && state.valid
            && streets.isSubset(of: [.east, .west, .marketHidden]) && streets != .marketHidden
    }
}

/// The writer publishes a complete file before signalling. Readers open
/// the fixed name once, on a background queue, and never create anything.
struct SceneFile {
    enum Failure: Error { case unsafe, invalid, expired }
    private let root: URL
    private let directory = "Presentation", name = "Scene.json"
    private let limit = VillageState.byteLimit + 4096

    // A saver host's Foundation home can point into the host's container.
    // Use the account record, with caller-owned storage for concurrent hosts.
    static var support: URL? {
        var record = passwd(), result: UnsafeMutablePointer<passwd>?
        var storage = [CChar](repeating: 0, count: 16_384)
        return storage.withUnsafeMutableBufferPointer { bytes in
            guard getpwuid_r(getuid(), &record, bytes.baseAddress!, bytes.count, &result) == 0,
                  result != nil, let path = record.pw_dir, let home = String(validatingUTF8: path),
                  home.hasPrefix("/"), home != "/" else { return nil }
            return URL(fileURLWithPath: home, isDirectory: true)
                .appendingPathComponent("Library/Application Support/Stillwick", isDirectory: true)
        }
    }

    init(support: URL) { root = support }

    private func status(_ fd: Int32) throws -> stat {
        var info = stat()
        guard fstat(fd, &info) == 0, info.st_uid == getuid() else { throw Failure.unsafe }
        return info
    }

    // Pin each directory while opening its child. A path replacement cannot
    // redirect a subsequent read, write, rename or cleanup through a link.
    private func withDirectory<T>(create: Bool, _ body: (Int32) throws -> T) throws -> T {
        guard root.isFileURL else { throw Failure.unsafe }
        let flags = O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOFOLLOW
        if create, mkdir(root.path, 0o700) != 0, errno != EEXIST { throw Failure.unsafe }
        let parent = open(root.path, flags)
        guard parent >= 0 else { throw Failure.unsafe }
        defer { close(parent) }
        guard try status(parent).st_mode & 0o022 == 0 else { throw Failure.unsafe }
        if create, mkdirat(parent, directory, 0o700) != 0, errno != EEXIST { throw Failure.unsafe }
        let folder = openat(parent, directory, flags)
        guard folder >= 0 else { throw Failure.unsafe }
        defer { close(folder) }
        guard try status(folder).st_mode & 0o7777 == 0o700 else { throw Failure.unsafe }
        return try body(folder)
    }

    private func checkFile(_ info: stat) throws {
        guard info.st_mode == (S_IFREG | 0o600), info.st_uid == getuid(),
              info.st_nlink == 1 else { throw Failure.unsafe }
    }

    func publish(_ scene: SceneEnvelope) throws {
        guard scene.valid else { throw Failure.invalid }
        let data = try JSONEncoder().encode(scene)
        guard (1...limit).contains(data.count) else { throw Failure.invalid }
        try withDirectory(create: true) { folder in
            var old = stat()
            if fstatat(folder, name, &old, AT_SYMLINK_NOFOLLOW) == 0 {
                try checkFile(old)
            } else if errno != ENOENT { throw Failure.unsafe }

            let temporary = ".Scene-\(UUID().uuidString)"
            let fd = openat(folder, temporary, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW | O_CLOEXEC, 0o600)
            guard fd >= 0 else { throw Failure.unsafe }
            let file = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
            do {
                try checkFile(status(fd))
                try file.write(contentsOf: data)
                try file.close()
                guard renameat(folder, temporary, folder, name) == 0 else { throw Failure.unsafe }
            } catch {
                unlinkat(folder, temporary, 0)
                throw error
            }
        }
    }

    func read(ticket: UUID, now: TimeInterval) throws -> SceneEnvelope {
        let data: Data = try withDirectory(create: false) { folder in
            // Nonblocking open lets us reject a FIFO even without a writer.
            let fd = openat(folder, name, O_RDONLY | O_NONBLOCK | O_NOFOLLOW | O_CLOEXEC)
            guard fd >= 0 else { throw Failure.unsafe }
            defer { close(fd) }
            let info = try status(fd)
            try checkFile(info)
            guard (1...Int64(limit)).contains(info.st_size) else { throw Failure.invalid }
            let file = FileHandle(fileDescriptor: fd, closeOnDealloc: false)
            guard let data = try file.read(upToCount: Int(info.st_size)),
                  data.count == info.st_size, try status(fd).st_size == info.st_size
            else { throw Failure.invalid }
            return data
        }
        let scene = try JSONDecoder().decode(SceneEnvelope.self, from: data)
        guard scene.valid, scene.ticket == ticket else { throw Failure.invalid }
        guard now.isFinite, now >= scene.issued, now <= scene.issued + SceneEnvelope.lifetime else { throw Failure.expired }
        return scene
    }
}
