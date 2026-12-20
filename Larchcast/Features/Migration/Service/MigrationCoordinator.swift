import Foundation
import Observation

/// Persists the completed migration so the automatic run happens once.
struct MigrationMarkerStore: Sendable {
    let fileURL: URL

    init(fileURL: URL? = nil) {
        self.fileURL =
            fileURL ?? AppPaths.applicationSupport().appendingPathComponent("migration.json")
    }

    var hasCompleted: Bool {
        guard let marker = load(), marker.version >= 1 else { return false }
        return true
    }

    func load() -> MigrationMarker? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(MigrationMarker.self, from: data)
    }

    func save(_ marker: MigrationMarker) throws {
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        try encoder.encode(marker).write(to: fileURL, options: .atomic)
    }

    func remove() {
        try? FileManager.default.removeItem(at: fileURL)
    }
}

enum MigrationReadOutcome: Sendable {
    case plan(MigrationPlan)
    case needsPassphrase(source: MigrationSource, message: String?)
    case failed([String])
}

/// Reads every discovered source off-main, then merges them with the real field-by-field rules.
enum MigrationPlanBuilder {
    static func build(
        sources: [MigrationSource],
        passphrase: String?,
        workspace: URL,
        spelling: HotKeySpelling
    ) async -> MigrationReadOutcome {
        if let needing = sources.first(where: { $0.needsPassphrase }),
            passphrase?.isEmpty ?? true
        {
            return .needsPassphrase(source: needing, message: nil)
        }
        var entries: [MigrationMerger.SourcePayload] = []
        var skipped: [String] = []
        for source in sources {
            do {
                let payload = try await Task.detached(priority: .userInitiated) {
                    try MigrationReaders.read(
                        source: source, passphrase: passphrase, workspace: workspace,
                        spelling: spelling)
                }.value
                entries.append(.init(source: source, payload: payload))
            } catch let error as RaycastImportError {
                if case .incorrectPassphrase = error {
                    return .needsPassphrase(
                        source: source, message: error.localizedDescription)
                }
                if case .notRaycastFile = error {
                    return .needsPassphrase(source: source, message: nil)
                }
                skipped.append(
                    String(localized: "Couldn't read \(source.label): \(error.localizedDescription)"))
            } catch let error as MigrationError {
                if case .missingPassphrase = error {
                    return .needsPassphrase(source: source, message: nil)
                }
                skipped.append(
                    error.errorDescription ?? String(localized: "Couldn't read data from \(source.label)."))
            } catch let error as AlfredImportError {
                skipped.append(error.localizedDescription)
            } catch {
                skipped.append(
                    String(localized: "Couldn't read data from \(source.label)."))
            }
        }
        guard !entries.isEmpty else { return .failed(skipped) }
        let merged = MigrationMerger.merge(entries)
        let uniqueSkipped = appendUnique(merged.skipped, skipped)
        let plan = MigrationPlan(
            sources: sources, payload: merged, conflicts: merged.conflicts,
            skipped: uniqueSkipped, keychainItems: merged.keychainItems, workspace: workspace)
        return .plan(plan)
    }

    private static func appendUnique(_ base: [String], _ extra: [String]) -> [String] {
        var values = base
        for item in extra where !values.contains(item) { values.append(item) }
        return values
    }
}

/// Owns discovering sources, reading them, asking for a Raycast passphrase and applying once.
@MainActor
@Observable
final class MigrationCoordinator {
    enum Phase {
        case idle
        case preparing
        case needsPassphrase(label: String, message: String?)
        case ready(MigrationPlan)
        case applying
        case finished(MigrationResult)
        case failed([String])
    }

    private(set) var phase: Phase = .idle
    private(set) var plan: MigrationPlan?
    private(set) var lastResult: MigrationResult?
    private(set) var sources: [MigrationSource] = []
    /// The passphrase field's text; cleared after a successful run or a new start.
    var passphrase = ""
    private(set) var passphraseMessage: String?
    /// Set when a run discovered something the presenter should show.
    private(set) var needsPresentation = false

    private let core: AppCore
    private let home: URL
    private let workspaceRoot: URL?
    private let spelling: HotKeySpelling
    let markerStore: MigrationMarkerStore
    private var workspace: URL?

    init(
        core: AppCore,
        home: URL = FileManager.default.homeDirectoryForCurrentUser,
        markerStore: MigrationMarkerStore = MigrationMarkerStore(),
        workspaceRoot: URL? = nil,
        spelling: HotKeySpelling? = nil
    ) {
        self.core = core
        self.home = home
        self.markerStore = markerStore
        self.workspaceRoot = workspaceRoot
        self.spelling =
            spelling ?? HotKeySettingsFile(hotKeys: core.hotKeys).spelling
    }

    /// Automatic first-launch entry: runs only until a completed marker exists.
    /// Returns true when the caller should show the migration window.
    @discardableResult
    func runIfNeeded() async -> Bool {
        guard !markerStore.hasCompleted else { return false }
        needsPresentation = false
        await start(automatic: true)
        return needsPresentation
    }

    /// Settings → General → Re-run migration.
    @discardableResult
    func rerun() async -> Bool {
        needsPresentation = false
        await start(automatic: false)
        return needsPresentation
    }

    private func start(automatic: Bool) async {
        cleanupWorkspace()
        plan = nil
        passphrase = ""
        passphraseMessage = nil
        phase = .preparing
        let workspace = makeWorkspace()
        self.workspace = workspace
        let discovered = MigrationDiscovery.discover(home: home)
        sources = discovered
        guard !discovered.isEmpty else {
            // No legacy data: record the empty run so it does not scan on every launch.
            finish(result: MigrationResult(
                completedAt: Date(), sources: [], counts: MigrationCounts(), conflicts: [],
                skipped: [], keychainItems: [], redialGrants: MigrationGrants.redial))
            needsPresentation = !automatic
            return
        }
        if let needing = discovered.first(where: { $0.needsPassphrase }) {
            needsPresentation = true
            phase = .needsPassphrase(label: needing.label, message: nil)
            return
        }
        await readAndPrepare(sources: discovered, workspace: workspace)
    }

    /// Called by the migration window once the passphrase field is submitted.
    func submitPassphrase() async {
        guard case .needsPassphrase = phase, let workspace else { return }
        passphraseMessage = nil
        await readAndPrepare(sources: sources, workspace: workspace)
    }

    private func readAndPrepare(sources: [MigrationSource], workspace: URL) async {
        phase = .preparing
        let outcome = await MigrationPlanBuilder.build(
            sources: sources, passphrase: passphrase.isEmpty ? nil : passphrase,
            workspace: workspace, spelling: spelling)
        switch outcome {
        case .needsPassphrase(let source, let message):
            passphraseMessage = message
            needsPresentation = true
            phase = .needsPassphrase(label: source.label, message: message)
        case .failed(let messages):
            cleanupWorkspace()
            needsPresentation = true
            phase = .failed(messages)
        case .plan(let plan):
            self.plan = plan
            needsPresentation = true
            phase = .ready(plan)
        }
    }

    /// Applies the prepared plan. `allowDangerous` is the one confirmation for executable commands,
    /// extensions and capability switches.
    @discardableResult
    func apply(allowDangerous: Bool) async -> MigrationResult? {
        guard let prepared = plan else { return nil }
        phase = .applying
        let application = await MigrationApplier.apply(
            prepared, allowDangerous: allowDangerous, to: core)
        var result = MigrationResult(
            completedAt: Date(),
            sources: prepared.sources.map(\.label),
            counts: application.counts,
            conflicts: Self.appendUnique(prepared.conflicts, application.conflicts),
            skipped: Self.appendUnique(prepared.skipped, application.skipped),
            keychainItems: application.keychainItems,
            redialGrants: application.redialGrants)
        do {
            try markerStore.save(result.marker)
        } catch {
            result.skipped.append(String(localized: "Couldn't save the migration record."))
        }
        cleanupWorkspace()
        passphrase = ""
        passphraseMessage = nil
        plan = nil
        lastResult = result
        phase = .finished(result)
        needsPresentation = false
        return result
    }

    /// Leaves the summary open without applying anything, for a later retry.
    func cancel() {
        cleanupWorkspace()
        plan = nil
        passphrase = ""
        passphraseMessage = nil
        phase = .idle
        needsPresentation = false
    }

    func finishPresentation() {
        needsPresentation = false
        switch phase {
        case .finished:
            phase = .idle
        case .ready, .needsPassphrase, .failed:
            cleanupWorkspace()
            plan = nil
            passphrase = ""
            passphraseMessage = nil
            phase = .idle
        case .idle, .preparing, .applying:
            break
        }
    }

    private func finish(result: MigrationResult) {
        try? markerStore.save(result.marker)
        lastResult = result
        phase = .finished(result)
        cleanupWorkspace()
    }

    private func makeWorkspace() -> URL {
        let base =
            workspaceRoot
            ?? FileManager.default.temporaryDirectory.appendingPathComponent(
                "Larchcast-Migration-\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base
    }

    private func cleanupWorkspace() {
        if let workspace { try? FileManager.default.removeItem(at: workspace) }
        workspace = nil
    }

    private static func appendUnique(_ base: [String], _ extra: [String]) -> [String] {
        var values = base
        for item in extra where !values.contains(item) { values.append(item) }
        return values
    }
}
