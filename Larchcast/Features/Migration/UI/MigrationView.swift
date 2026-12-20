import SwiftUI

/// The one migration window: sources, passphrase for a Raycast export, one confirmation, summary.
struct MigrationView: View {
    @Bindable var coordinator: MigrationCoordinator
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            ScrollView {
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Theme.Spacing.xxl)
            }
            Divider()
            footer
                .padding(.horizontal, Theme.Spacing.xxl)
                .padding(.vertical, Theme.Spacing.xl)
        }
        .frame(minWidth: 560, minHeight: 440)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var header: some View {
        HStack(spacing: Theme.Spacing.lg) {
            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.title2.weight(.medium))
                .foregroundStyle(Theme.Colors.brand)
                .frame(width: 36, height: 36)
                .background(Theme.Colors.brand.opacity(0.12), in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Migration").font(.title2.weight(.semibold))
                Text("Bring your Tinycast, Raycast, Alfred and Pipcast data into Larchcast.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.xxl)
        .padding(.vertical, Theme.Spacing.xl)
    }

    @ViewBuilder private var content: some View {
        switch coordinator.phase {
        case .idle, .preparing:
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ProgressView()
                Text("Looking for data from Tinycast, Raycast, Alfred and Pipcast…")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                if !coordinator.sources.isEmpty { sourceList(coordinator.sources) }
            }
        case .needsPassphrase(let label, let message):
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                sourceList(coordinator.sources)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Passphrase").font(.headline)
                    Text("Enter the passphrase for \(label). Every Raycast export is encrypted.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    SecureField(String(localized: "Passphrase"), text: $coordinator.passphrase)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 320)
                        .onSubmit { Task { await coordinator.submitPassphrase() } }
                    if let message {
                        Label(message, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(Theme.Colors.warning)
                            .font(.callout)
                    }
                }
            }
        case .ready(let plan):
            ready(plan)
        case .applying:
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ProgressView()
                Text("Importing…").font(.callout).foregroundStyle(.secondary)
            }
        case .finished(let result):
            finished(result)
        case .failed(let messages):
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Label(
                    String(localized: "Migration Couldn't Finish"),
                    systemImage: "exclamationmark.triangle.fill"
                )
                .font(.headline)
                .foregroundStyle(Theme.Colors.warning)
                if !messages.isEmpty {
                    messageList(messages, symbol: "xmark.circle")
                }
            }
        }
    }

    @ViewBuilder private func ready(_ plan: MigrationPlan) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxl) {
            sourceList(plan.sources)
            counts(plan.payload.previewCounts)
            if !plan.conflicts.isEmpty {
                section(String(localized: "Conflicts"), messages: plan.conflicts, symbol: "arrow.triangle.branch")
            }
            if !plan.skipped.isEmpty {
                section(String(localized: "Skipped"), messages: plan.skipped, symbol: "minus.circle")
            }
            if !plan.danger.isEmpty {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Label(
                        String(localized: "Review Before Importing"),
                        systemImage: "exclamationmark.shield"
                    )
                    .font(.headline)
                    Text("Allowing also adds executable items and turns on feature switches.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    if plan.danger.executableCommands > 0 {
                        Text("\(plan.danger.executableCommands) custom commands will be available.")
                            .font(.callout)
                    }
                    if plan.danger.extensionInstalls > 0 {
                        Text("\(plan.danger.extensionInstalls) extensions are third-party JavaScript run on this Mac.")
                            .font(.callout)
                    }
                    if !plan.danger.capabilitySwitches.isEmpty {
                        Text(
                            "Turns on: \(capabilityList(plan.danger.capabilitySwitches))"
                        )
                        .font(.callout)
                    }
                }
                .padding(Theme.Spacing.xl)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    Theme.Colors.warning.opacity(0.12),
                    in: RoundedRectangle(cornerRadius: Theme.Radius.card)
                )
            }
        }
    }

    @ViewBuilder private func finished(_ result: MigrationResult) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxl) {
            if result.sources.isEmpty {
                Text("Nothing to Import").font(.headline)
            } else {
                Text("Import Summary").font(.headline)
                sourceListNames(result.sources)
                counts(result.counts)
            }
            if !result.conflicts.isEmpty {
                section(String(localized: "Conflicts"), messages: result.conflicts, symbol: "arrow.triangle.branch")
            }
            if !result.skipped.isEmpty {
                section(String(localized: "Skipped"), messages: result.skipped, symbol: "minus.circle")
            }
            if !result.redialGrants.isEmpty {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Permissions to Grant Again").font(.headline)
                    Text(
                        "These permissions belong to the old app's bundle ID. Grant them again when Larchcast first needs them."
                    )
                    .font(.callout).foregroundStyle(.secondary)
                    Text(result.redialGrants.joined(separator: ", "))
                        .font(.callout)
                }
            }
            if !result.keychainItems.isEmpty {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Items to Re-enter").font(.headline)
                    Text(
                        "These items stay in the old app's Keychain and can't be read here. Enter them again in Settings."
                    )
                    .font(.callout).foregroundStyle(.secondary)
                    Text(result.keychainItems.joined(separator: ", "))
                        .font(.callout)
                }
            }
        }
    }

    private func sourceList(_ sources: [MigrationSource]) -> some View {
        sourceListNames(sources.map(\.label))
    }

    private func sourceListNames(_ names: [String]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Sources").font(.headline)
            Text(names.joined(separator: ", "))
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder private func counts(_ counts: MigrationCounts) -> some View {
        let rows: [(String, Int)] = [
            (String(localized: "Settings"), counts.settings),
            (String(localized: "Shortcuts"), counts.hotkeys),
            (String(localized: "Favorites"), counts.favorites),
            (String(localized: "Aliases"), counts.aliases),
            (String(localized: "Search Scopes"), counts.searchScopes),
            (String(localized: "Snippets"), counts.snippets),
            (String(localized: "Notes"), counts.notes),
            (String(localized: "Clipboard History"), counts.clipboard),
            (String(localized: "Quicklinks"), counts.quicklinks),
            (String(localized: "Custom Commands"), counts.customCommands),
            (String(localized: "Extensions"), counts.extensions),
            (String(localized: "Extension Data"), counts.extensionData),
            (String(localized: "Learned Items"), counts.learning),
            (String(localized: "Hidden Items"), counts.hiddenItems),
            (String(localized: "Pinned Emoji"), counts.pinnedEmoji),
        ]
        let shown = rows.filter { $0.1 > 0 }
        if shown.isEmpty {
            Text("Nothing to Import").font(.callout).foregroundStyle(.secondary)
        } else {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Grid(alignment: .leading, horizontalSpacing: Theme.Spacing.xl, verticalSpacing: Theme.Spacing.xs) {
                    ForEach(shown, id: \.0) { title, value in
                        GridRow {
                            Text(title).foregroundStyle(.secondary)
                            Text(verbatim: "\(value)").monospacedDigit()
                        }
                    }
                }
            }
        }
    }

    private func section(_ title: String, messages: [String], symbol: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title).font(.headline)
            messageList(messages, symbol: symbol)
        }
    }

    private func messageList(_ messages: [String], symbol: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            ForEach(messages, id: \.self) { message in
                Label {
                    Text(message).fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: symbol).foregroundStyle(.secondary)
                }
                .font(.callout)
            }
        }
    }

    private func capabilityList(_ capabilities: Set<MigrationCapability>) -> String {
        capabilities.sorted { $0.title < $1.title }.map(\.title).joined(separator: ", ")
    }

    @ViewBuilder private var footer: some View {
        HStack(spacing: Theme.Spacing.md) {
            switch coordinator.phase {
            case .needsPassphrase:
                Spacer()
                Button("Cancel") { coordinator.cancel(); onDone() }
                    .keyboardShortcut(.cancelAction)
                Button("Continue") { Task { await coordinator.submitPassphrase() } }
                    .keyboardShortcut(.defaultAction)
                    .disabled(coordinator.passphrase.isEmpty)
            case .ready(let plan):
                Button("Not Now") { coordinator.cancel(); onDone() }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                if !plan.danger.isEmpty {
                    Button("Skip Commands and Switches") {
                        Task { _ = await coordinator.apply(allowDangerous: false) }
                    }
                    Button("Allow and Import") {
                        Task { _ = await coordinator.apply(allowDangerous: true) }
                    }
                    .keyboardShortcut(.defaultAction)
                } else {
                    Button("Import") {
                        Task { _ = await coordinator.apply(allowDangerous: false) }
                    }
                    .keyboardShortcut(.defaultAction)
                }
            case .failed:
                Spacer()
                Button("Close") { coordinator.cancel(); onDone() }
                    .keyboardShortcut(.cancelAction)
                Button("Retry") { Task { _ = await coordinator.rerun() } }
                    .keyboardShortcut(.defaultAction)
            case .finished:
                Spacer()
                Button("Done") { onDone() }
                    .keyboardShortcut(.defaultAction)
            case .idle, .preparing, .applying:
                ProgressView().controlSize(.small)
                Spacer()
            }
        }
    }
}
