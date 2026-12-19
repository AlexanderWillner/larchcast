// Modified for the Larchcast fork on 2026-12-19.
// Larchcast modifications Copyright (C) 2026 Alexander Willner.
// Based on Tinycast, Copyright (C) 2026 Abue Ammar, AGPL-3.0-or-later.
import AppKit
import SwiftUI

/// The support window's lifecycle. Every route lands here, so the anchor moves once per showing.
@MainActor
final class SupportCoordinator {
    /// The one place the support page URL is written down; every surface links to this.
    static let supportPage = URL(string: "https://larchcast.netcee.de/support")!

    private let store: SupportReminderStore
    /// Environment injection and activity reads only — never for state this type owns.
    private unowned let core: AppCore
    private lazy var window = AppWindowController(
        title: String(localized: "Support Larchcast"), contentSize: SupportWindowView.initialSize,
        activation: core.activationPolicy)

    init(store: SupportReminderStore, core: AppCore) {
        self.store = store
        self.core = core
    }

    func showSupport() {
        store.markAsked()
        window.show {
            SupportWindowView(support: self)
                .environment(self.core.settings)
        }
    }

    /// The reminder's path: it asks only when nothing else has the user's attention.
    func presentIfDue() {
        guard core.canInterruptUser else { return }
        showSupport()
    }

    func openSupportPage() {
        NSWorkspace.shared.open(Self.supportPage)
        window.close()
    }

    /// The window takes the height its content measured, so nothing is padded out with space.
    func fit(height: CGFloat) {
        window.fitContent(width: SupportWindowView.width, height: height)
    }

    func focusExisting() -> Bool {
        window.focus()
    }
}
