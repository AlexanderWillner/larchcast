import Foundation
import os

@MainActor
@Observable
final class UpdateCoordinator {
    enum Stage: Equatable {
        case idle
        case checking
        case available(AvailableRelease)
        case installing(AvailableRelease, UpdateInstaller.Phase)
        case readyToRelaunch
        case failed(UpdateFailure)
    }

    private(set) var stage: Stage = .idle

    private let store: UpdateCheckStore
    /// For other features only — never for state this type owns.
    private unowned let core: AppCore
    @ObservationIgnored private var installTask: Task<Void, Never>?
    @ObservationIgnored private var replacementTask: Task<Void, Never>?
    @ObservationIgnored private var staged: UpdateInstaller.Staged?
    private static let replacementPollInterval = Duration.seconds(1)
    /// A copy still being written fails its seal; one that never passes is not ours to launch.
    private static let sealAttempts = 30
    private static let logger = Logger(subsystem: "de.netcee.larchcast.app", category: "Updates")

    init(store: UpdateCheckStore, core: AppCore) {
        self.store = store
        self.core = core
    }

    /// A local build has no release stream, so it does not advertise the command either.
    func applyEnabled() {
        core.appIndex.setCommandsVisible([.checkForUpdates], store.channel.updatesItself)
    }

    func applyAutomaticChecking() {
        if core.settings.automaticallyCheckForUpdates {
            store.start()
        } else {
            store.stop()
        }
    }

    // MARK: - Status

    var updatesItself: Bool { store.channel.updatesItself }
    var isChecking: Bool { store.isChecking }
    var lastCheckedAt: Date? { store.lastCheckedAt }
    var availableVersion: AppVersion? { store.update?.version }

    // MARK: - Entry points

    /// Never re-offers an update under way: that would discard it.
    func checkForUpdates() {
        guard store.channel.updatesItself else {
            core.showMessage(
                String(localized: "This is a local build — rebuild it to move it forward."),
                tone: .neutral)
            return
        }
        if staged != nil { stage = .readyToRelaunch }
        switch stage {
        case .installing, .readyToRelaunch:
            showPill()
        case .checking:
            break
        case .idle, .available, .failed:
            check()
        }
    }

    /// The automatic path: the pill waits for the next palette open and never interrupts.
    func offer(_ release: AvailableRelease) {
        guard core.settings.automaticallyCheckForUpdates, staged == nil else { return }
        switch stage {
        case .checking, .installing, .readyToRelaunch:
            break
        case .idle, .available, .failed:
            stage = .available(release)
        }
    }

    // MARK: - Actions

    func install() {
        guard let release = pendingRelease else { return }
        stage = .installing(release, .downloading(received: 0, expected: release.assetSize))
        staged = nil
        let installer = self.installer
        // Hoisted: nesting the hop inside the task body would re-capture its weak `self`.
        let onProgress: @Sendable (UpdateInstaller.Phase) -> Void = { [weak self] phase in
            Task { @MainActor in self?.report(phase, for: release) }
        }
        installTask = Task { [weak self] in
            do {
                let staged = try await installer.prepare(release, onProgress: onProgress)
                self?.staged = staged
                self?.store.recordInstall(of: release.version)
                self?.stage = .readyToRelaunch
            } catch is CancellationError {
                self?.stage = .available(release)
            } catch let failure as UpdateFailure {
                self?.stage = .failed(failure)
            } catch {
                self?.stage = .failed(.downloadFailed(error.localizedDescription))
            }
        }
    }

    func dismiss() {
        switch stage {
        case .installing:
            installTask?.cancel()
            installTask = nil
        case .available, .readyToRelaunch, .failed:
            stage = .idle
        case .idle, .checking:
            break
        }
    }

    func showFailure() {
        guard case .failed(let failure) = stage else { return }
        let message = [failure.errorDescription, failure.recoverySuggestion]
            .compactMap(\.self)
            .joined(separator: " ")
        Task {
            let retry = await core.reportFailure(
                title: String(localized: "Update failed"), message: message,
                symbol: "arrow.down.circle", recovery: String(localized: "Try Again"))
            if retry, case .failed = stage { install() }
        }
    }

    func relaunch() {
        core.relaunch()
    }

    /// Homebrew run from inside Larchcast never quits its host, so it never reopens it either.
    func installedCopyChanged() {
        guard replacementTask == nil else { return }
        replacementTask = Task { [weak self] in
            await self?.relaunchOnceReplacementSettles()
            self?.replacementTask = nil
        }
    }

    func installStagedUpdate() {
        guard let staged else { return }
        self.staged = nil
        do {
            try installer.install(staged)
        } catch {
            Self.logger.error(
                "Installing the staged update failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    // MARK: - Private

    private func relaunchOnceReplacementSettles() async {
        var failedSeals = 0
        while !Task.isCancelled {
            switch replacementDecision() {
            case .keepRunning:
                return
            case .wait:
                break
            case .relaunch:
                guard await Self.isSealed(Bundle.main.bundleURL) else {
                    failedSeals += 1
                    if failedSeals >= Self.sealAttempts { return }
                    break
                }
                // Re-asked: the palette may have opened while the seal was being checked.
                guard !Task.isCancelled, replacementDecision() == .relaunch else { break }
                relaunch()
                return
            }
            do {
                try await Task.sleep(for: Self.replacementPollInterval)
            } catch {
                return
            }
        }
    }

    private func replacementDecision() -> BundleReplacementPolicy.Decision {
        guard let running = BundleReplacementPolicy.Identity(info: Bundle.main.infoDictionary)
        else { return .keepRunning }
        let installed = BundleReplacementPolicy.Identity(
            info: UpdateInstaller.info(at: Bundle.main.bundleURL))
        return BundleReplacementPolicy.decide(
            running: running, installed: installed, isInstallingItself: isInstallingItself,
            isHostingHomebrew: DescendantProcessScanner.executablePaths().contains(
                where: BundleReplacementPolicy.isHomebrew),
            blocker: UpdateReadiness.evaluate(core.currentActivity))
    }

    /// Our own install already offers Relaunch, and must not be pre-empted by its own swap.
    private var isInstallingItself: Bool {
        switch stage {
        case .installing, .readyToRelaunch: return true
        case .idle, .checking, .available, .failed: return false
        }
    }

    @concurrent
    private nonisolated static func isSealed(_ bundleURL: URL) async -> Bool {
        BundleSignature.trustedHash(of: bundleURL, releaseSigned: true) != nil
    }

    private func check() {
        stage = .checking
        core.showProgress(String(localized: "Checking for updates…"))
        Task { [weak self] in
            guard let self else { return }
            let answered = await store.check()
            if let release = store.update {
                core.hideProgress()
                stage = .available(release)
                showPill()
                return
            }
            stage = .idle
            if answered {
                core.showMessage(
                    String(localized: "\(Bundle.main.appDisplayName) is up to date"))
            } else {
                core.showMessage(
                    String(localized: "Larchcast could not reach GitHub."), tone: .danger)
            }
        }
    }

    private func showPill() {
        guard !core.paletteCoordinator.isVisible else { return }
        core.paletteCoordinator.showPalette(mode: .launcher, restoreAnyMode: true)
    }

    private func report(_ phase: UpdateInstaller.Phase, for release: AvailableRelease) {
        guard case .installing = stage else { return }
        stage = .installing(release, phase)
    }

    private var pendingRelease: AvailableRelease? {
        switch stage {
        case .available(let release), .installing(let release, _):
            return release
        case .idle, .checking, .readyToRelaunch, .failed:
            return store.update
        }
    }

    private var installer: UpdateInstaller {
        UpdateInstaller(
            bundleURL: Bundle.main.bundleURL,
            stagingDirectory: AppPaths.caches().appendingPathComponent("Updates", isDirectory: true))
    }
}
