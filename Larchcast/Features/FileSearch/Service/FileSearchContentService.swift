import CoreServices
import Foundation

/// Content matches from DigUp's own index, through the CLI it ships. Larchcast indexes nothing.
enum FileSearchContentService {
    /// No DigUp, a filter it can't answer, or a failed run is no hits: the filename rows stand alone.
    nonisolated static func search(
        query: String, filter: FileSearchFilter, policy: FileSearchPolicy
    ) async -> [FileSearchResult] {
        guard let arguments = FileSearchContentQuery.arguments(for: query, filter: filter),
            let executable = helperURL()
        else { return [] }
        guard let data = await run(executable, arguments: arguments) else { return [] }
        return FileSearchContentQuery.paths(fromJSON: data)
            .lazy
            .filter { !isExcluded($0, policy: policy) }
            .compactMap { resolve($0, homeDirectory: policy.homeDirectory) }
            .prefix(FileSearchContentQuery.resultLimit)
            .map { $0 }
    }

    private nonisolated static func helperURL() -> URL? {
        guard
            let apps = LSCopyApplicationURLsForBundleIdentifier(
                FileSearchContentQuery.bundleIdentifier as CFString, nil)?
                .takeRetainedValue() as? [URL]
        else { return nil }
        return apps.lazy
            .map { $0.appending(path: FileSearchContentQuery.helperPath) }
            .first { FileManager.default.isExecutableFile(atPath: $0.path) }
    }

    private nonisolated static func isExcluded(_ path: String, policy: FileSearchPolicy) -> Bool {
        guard policy.prior(of: path) > 0 else { return true }
        if !policy.includesHiddenFiles,
            path.split(separator: "/").contains(where: { $0.hasPrefix(".") })
        {
            return true
        }
        let name = (path as NSString).lastPathComponent
        guard !name.isEmpty else { return true }
        let length = name.utf8.count
        return name.withCString { pointer in
            policy.ignore.excludes(name: pointer, length: length, path: { path })
        }
    }

    private nonisolated static func resolve(_ path: String, homeDirectory: URL) -> FileSearchResult? {
        var info = stat()
        guard stat(path, &info) == 0, info.st_mode & S_IFMT == S_IFREG else { return nil }
        return FileSearchResult(
            url: URL(filePath: path), isDirectory: false, homeDirectory: homeDirectory)
    }

    private final class ProcessHandle: @unchecked Sendable {
        private let lock = NSLock()
        private var process: Process?
        private var cancelled = false

        func set(_ process: Process) {
            lock.lock()
            self.process = process
            let shouldTerminate = cancelled
            lock.unlock()
            if shouldTerminate, process.isRunning { process.terminate() }
        }

        func cancel() {
            lock.lock()
            cancelled = true
            let process = self.process
            lock.unlock()
            if let process, process.isRunning { process.terminate() }
        }
    }

    /// Cancelling the caller terminates the helper, so a superseded query stops encoding at once.
    private nonisolated static func run(_ executable: URL, arguments: [String]) async -> Data? {
        let handle = ProcessHandle()
        return await withTaskCancellationHandler {
            await Task.detached(priority: .userInitiated) {
                let process = Process()
                process.executableURL = executable
                process.arguments = arguments
                let output = Pipe()
                process.standardOutput = output
                process.standardError = FileHandle.nullDevice
                guard let exit = try? process.runObservingExit() else { return nil as Data? }
                handle.set(process)
                // Read before waiting: a full pipe would otherwise block the helper forever.
                let data = try? output.fileHandleForReading.readToEnd()
                exit.wait()
                return process.terminationStatus == 0 ? (data ?? Data()) : nil
            }.value
        } onCancel: {
            handle.cancel()
        }
    }
}
