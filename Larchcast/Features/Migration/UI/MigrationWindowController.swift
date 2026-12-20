import AppKit
import SwiftUI

/// Shows the migration window once and tears it down when it closes.
@MainActor
final class MigrationWindowController {
    private let coordinator: MigrationCoordinator
    private let activation: ActivationPolicy?
    private var window: AppWindowController?
    private var onFinish: (() -> Void)?

    init(coordinator: MigrationCoordinator, activation: ActivationPolicy? = nil) {
        self.coordinator = coordinator
        self.activation = activation
    }

    @discardableResult
    func present(onFinish: @escaping () -> Void = {}) -> Bool {
        if let window {
            self.onFinish = onFinish
            window.focus()
            return true
        }
        self.onFinish = onFinish
        let controller = AppWindowController(
            title: String(localized: "Migration"),
            contentSize: CGSize(width: 600, height: 520),
            minimumSize: CGSize(width: 520, height: 400),
            resizable: true, autosaveName: "Migration",
            activation: activation,
            onClose: { [weak self] in self?.didClose() })
        let shown = controller.show { [coordinator] in
            MigrationView(coordinator: coordinator) { [weak self] in
                self?.window?.close()
            }
            .motionScope()
        }
        if shown { window = controller }
        return shown
    }

    func focus() -> Bool {
        window?.focus() ?? false
    }

    private func didClose() {
        window = nil
        coordinator.finishPresentation()
        let finish = onFinish
        onFinish = nil
        finish?()
    }
}
