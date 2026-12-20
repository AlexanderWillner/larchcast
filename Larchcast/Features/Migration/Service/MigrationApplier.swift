import Foundation

struct MigrationApplication: Sendable, Equatable {
    var counts = MigrationCounts()
    var conflicts: [String] = []
    var skipped: [String] = []
    var redialGrants: [String] = MigrationGrants.redial
    var keychainItems: [String] = []
}

/// Applies a merged migration plan to the live stores. Safe fields always apply; executable
/// commands, extension installation and capability switches need `allowDangerous`.
@MainActor
enum MigrationApplier {
    static func apply(
        _ plan: MigrationPlan, allowDangerous: Bool, to core: AppCore
    ) async -> MigrationApplication {
        var result = MigrationApplication()
        result.conflicts = plan.conflicts
        result.skipped = plan.skipped
        result.keychainItems = plan.payload.keychainItems
        let payload = plan.payload
        let capabilities = capabilitiesForApplication(payload, allowDangerous: allowDangerous)

        // 1. Settings, field by field. Capability-shaped fields wait for confirmation.
        if let prepared = settingsForApplication(payload, allowDangerous: allowDangerous) {
            var backup = SettingsBackup()
            backup.settings = prepared
            var summary = SettingsBackup.ApplySummary()
            backup.apply(to: core, into: &summary)
            result.counts.settings += summary.settingsFields
        }
        result.counts.searchScopes = payload.settings?.searchScopes?.count ?? 0

        // 2. Custom folder paths; their existing files are the imported content.
        if let folders = payload.customFolders {
            if let snippets = folders.snippetsFolder, AppPaths.isFolderPath(snippets) {
                core.settings.snippetsFolder = snippets
                result.counts.settings += 1
            }
            if let notes = folders.notesFolder, AppPaths.isFolderPath(notes) {
                core.settings.notesFolder = notes
                result.counts.settings += 1
            }
        }

        // 3. Favorites, visibility, aliases and pinned emoji merge into what is already here.
        if let incoming = payload.favoriteApps {
            let merged = appendUnique(core.favorites.keys, incoming)
            result.counts.favorites = merged.count - core.favorites.keys.count
            if merged != core.favorites.keys { core.favorites.replace(keys: merged) }
        }
        if payload.hiddenLauncherItems != nil || payload.hiddenLauncherKinds != nil {
            let items = appendUnique(Array(core.visibility.hiddenItemKeys), payload.hiddenLauncherItems ?? [])
            let kinds = appendUnique(Array(core.visibility.disabledKinds), payload.hiddenLauncherKinds ?? [])
            let added = (items.count - core.visibility.hiddenItemKeys.count)
                + (kinds.count - core.visibility.disabledKinds.count)
            result.counts.hiddenItems = added
        }

        // 4. Snippets before hotkeys so snippet bindings can resolve their file names.
        var snippetFilenames: [String: String] = [:]
        let snippetsFolderChosen = payload.customFolders?.snippetsFolder != nil
        let hasSnippetWork =
            (!snippetsFolderChosen && !(payload.snippets ?? []).isEmpty)
            || payload.hotkeys?.snippets?.isEmpty == false
        if hasSnippetWork {
            await core.snippetsStore.start()
        }
        if !snippetsFolderChosen, let snippets = payload.snippets, !snippets.isEmpty {
            do {
                let created = try await core.snippetsStore.importSnippets(snippets)
                result.counts.snippets = created.count
                let stored = core.snippetsStore.snippets
                for snippet in snippets {
                    let base = URL(fileURLWithPath: snippet.name).lastPathComponent
                    if let match = stored.first(where: {
                        $0.snippet.name == snippet.name && $0.snippet.text == snippet.text
                    }) {
                        snippetFilenames[base] = match.fileURL.lastPathComponent
                    } else if let match = stored.first(where: {
                        $0.snippet.text == snippet.text && $0.snippet.keyword == snippet.keyword
                    }) {
                        snippetFilenames[base] = match.fileURL.lastPathComponent
                    }
                }
            } catch {
                result.skipped.append(
                    String(localized: "Couldn't import snippets: \(error.localizedDescription)"))
            }
        }
        if hasSnippetWork {
            for record in core.snippetsStore.snippets {
                let name = record.fileURL.lastPathComponent
                snippetFilenames[URL(fileURLWithPath: name).deletingPathExtension().lastPathComponent] = name
            }
        }

        // 5. Notes deduplicate against what the notes folder already holds, by body.
        let notesFolderChosen = payload.customFolders?.notesFolder != nil
        if !notesFolderChosen, let notes = payload.notes, !notes.isEmpty {
            let existing = await core.notesStore.syncedSources(createIfMissing: false) ?? [:]
            var bodies = Set(existing.values)
            var incoming: [NotesRepository.Incoming] = []
            for note in notes where bodies.insert(note.body).inserted {
                incoming.append(NotesRepository.Incoming(title: note.title, source: note.body))
            }
            if !incoming.isEmpty {
                result.counts.notes = await core.notesStore.importNotes(incoming)
            }
        }

        // 6. Quicklinks keep their identifiers so hotkeys and aliases attach, with a fresh id
        // only when an old id collides with a different local row.
        let (quicklinkAliasMap, addedQuicklinks) = applyQuicklinks(payload, to: core)
        result.counts.quicklinks = addedQuicklinks
        applyAliases(
            payload.launcherAliases, quicklinks: payload.quicklinks,
            quicklinkAliasMap: quicklinkAliasMap, to: core, result: &result)

        if let pinned = payload.pinnedEmoji {
            let merged = appendUnique(core.pinnedEmoji.glyphs, pinned)
            result.counts.pinnedEmoji = merged.count - core.pinnedEmoji.glyphs.count
            if merged != core.pinnedEmoji.glyphs { core.pinnedEmoji.replace(merged) }
        }

        // 7. Launcher learning replaces only when the source delivered a table.
        if let learning = payload.learning {
            var applied = 0
            if let ranking = learning.ranking {
                core.launcherRanking.replace(ranking)
                applied += ranking.count
            }
            if let emoji = learning.emoji {
                core.frequentEmoji.replace(emoji)
                applied += emoji.count
            }
            if let calculator = learning.calculator {
                core.calcHistory.replace(calculator)
                applied += calculator.count
            }
            result.counts.learning = applied
        }

        // 8. Clipboard moves staged images into the live images folder, deduplicating rows.
        if let clipboard = payload.clipboard, !clipboard.isEmpty {
            let dbURL = core.clipboardStore.dbURL
            let images = core.clipboardStore.imagesDir
            let count = await Task.detached(priority: .utility) {
                ClipboardStore.importStoredItems(
                    inDatabaseAt: dbURL, adoptingImagesInto: images, clipboard)
            }.value
            result.counts.clipboard = count
            if count > 0 { core.clipboardStore.load() }
        }

        // 9. Executable custom commands and third-party extensions need the one confirmation.
        let commands = commandsToApply(payload, allowDangerous: allowDangerous)
        if !commands.isEmpty {
            let added = applyCustomCommands(commands, to: core, result: &result)
            result.counts.customCommands = added
        } else if let skippedCommands = payload.customCommands, !skippedCommands.isEmpty {
            result.skipped.append(
                String(
                    localized: "Skipped \(skippedCommands.count) custom commands until you allow them."))
        }
        let extensions = extensionsToApply(payload, allowDangerous: allowDangerous)
        if !extensions.isEmpty {
            await applyExtensions(extensions, capabilities: capabilities, to: core, result: &result)
        } else if let skippedExtensions = payload.extensions, !skippedExtensions.isEmpty {
            result.skipped.append(
                String(
                    localized: "Skipped \(skippedExtensions.count) extensions until you allow them."))
        }

        // 10. Capability switches are applied only with the single confirmation.
        if allowDangerous {
            applyCapabilities(capabilities, to: core)
        } else if !capabilities.isEmpty {
            result.skipped.append(String(localized: "Skipped feature switches until you allow them."))
        }

        // 11. Hotkeys last: every target and renamed snippet exists by now.
        if var hotkeys = payload.hotkeys {
            remapHotkeys(
                &hotkeys, quicklinkAliasMap: quicklinkAliasMap,
                snippetFilenames: snippetFilenames)
            var backup = SettingsBackup()
            backup.hotkeys = hotkeys
            var summary = SettingsBackup.ApplySummary()
            backup.apply(to: core, into: &summary)
            result.counts.hotkeys = summary.hotkeys
            result.conflicts.append(contentsOf: summary.conflicts.map(\.reason))
            if summary.missingTargets > 0 {
                result.skipped.append(
                    String(
                        localized: "Skipped \(summary.missingTargets) shortcuts whose target isn't available."))
            }
        }
        if hasSnippetWork, !core.settings.snippetsEnabled {
            core.snippetsStore.stop()
        }
        return result
    }

    // MARK: - Confirmation gate

    /// The one confirmation lets executable items and capability-granting fields pass; without it
    /// they are stripped here, before any store sees them.
    static func settingsForApplication(
        _ payload: MigrationPayload, allowDangerous: Bool
    ) -> SettingsBackup.SettingsData? {
        var settings = payload.settings
        if !allowDangerous { settings?.customCommandsEnabled = nil }
        return settings
    }

    static func capabilitiesForApplication(
        _ payload: MigrationPayload, allowDangerous: Bool
    ) -> Set<MigrationCapability> {
        guard allowDangerous else { return [] }
        var capabilities = payload.capabilitySwitches
        if payload.settings?.customCommandsEnabled == true {
            capabilities.insert(.customCommands)
        }
        return capabilities
    }

    static func commandsToApply(
        _ payload: MigrationPayload, allowDangerous: Bool
    ) -> [CustomCommand] {
        allowDangerous ? payload.customCommands ?? [] : []
    }

    static func extensionsToApply(
        _ payload: MigrationPayload, allowDangerous: Bool
    ) -> [MigrationExtension] {
        allowDangerous ? payload.extensions ?? [] : []
    }

    // MARK: - Quicklinks and aliases

    private static func applyQuicklinks(
        _ payload: MigrationPayload, to core: AppCore
    ) -> (aliasMap: [UUID: UUID], added: Int) {
        guard let incoming = payload.quicklinks, !incoming.isEmpty else { return ([:], 0) }
        let existing = core.quicklinks.quicklinks
        var merged = existing
        var names = Set(existing.map { normalized($0.name) })
        var links = Set(existing.map { normalized($0.link) })
        var aliasMap: [UUID: UUID] = [:]
        var additions = 0
        for item in incoming {
            let candidate = item.quicklink
            let name = normalized(candidate.name)
            let link = normalized(candidate.link)
            guard !name.isEmpty, !link.isEmpty else { continue }
            if let same = existing.first(where: { normalized($0.name) == name }),
                normalized(same.link) == link
            {
                aliasMap[candidate.id] = same.id
                continue
            }
            if let sameLink = existing.first(where: { normalized($0.link) == link }) {
                aliasMap[candidate.id] = sameLink.id
                continue
            }
            if names.contains(name) || links.contains(link) {
                continue
            }
            names.insert(name)
            links.insert(link)
            var value = candidate
            if existing.contains(where: { $0.id == candidate.id }) {
                value = copy(candidate, id: UUID())
            }
            aliasMap[candidate.id] = value.id
            merged.append(value)
            additions += 1
        }
        guard additions > 0 else { return (aliasMap, 0) }
        let before = existing.count
        _ = core.quicklinkCoordinator.replaceQuicklinks(merged)
        let after = core.quicklinks.quicklinks.count
        let delta = max(0, after - before)
        if delta < additions {
            // Invalid or duplicate links were refused by the store, never silently counted as added.
            return (aliasMap, delta)
        }
        return (aliasMap, delta)
    }

    private static func copy(_ link: Quicklink, id: UUID) -> Quicklink {
        Quicklink(
            id: id, name: link.name, link: link.link, openWithBundleID: link.openWithBundleID,
            iconSymbol: link.iconSymbol, isEnabled: link.isEnabled,
            showsInRootSearch: link.showsInRootSearch, pinnedAt: link.pinnedAt,
            createdAt: link.createdAt)
    }

    private static func applyAliases(
        _ aliases: [String: String]?, quicklinks: [MigrationQuicklink]?,
        quicklinkAliasMap: [UUID: UUID], to core: AppCore, result: inout MigrationApplication
    ) {
        var combined = aliases ?? [:]
        for item in quicklinks ?? [] {
            guard let alias = item.alias, !alias.isEmpty else { continue }
            let mapped = quicklinkAliasMap[item.quicklink.id] ?? item.quicklink.id
            let key = "quicklink:\(mapped.uuidString.lowercased())"
            if combined[key] == nil { combined[key] = alias }
        }
        guard !combined.isEmpty else { return }
        var current = core.aliases.aliases
        var added = 0
        for (key, value) in combined {
            let rewrittenKey = rewriteAliasKey(key, map: quicklinkAliasMap)
            guard let rewrittenKey else { continue }
            guard current[rewrittenKey] == nil else { continue }
            let cleaned = value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleaned.isEmpty else { continue }
            current[rewrittenKey] = value
            added += 1
        }
        result.counts.aliases = added
        if added > 0 { core.aliases.replace(current) }
    }

    private static func rewriteAliasKey(_ key: String, map: [UUID: UUID]) -> String? {
        guard key.hasPrefix(Quicklink.entryIDPrefix) else { return key }
        let suffix = String(key.dropFirst(Quicklink.entryIDPrefix.count))
        guard let old = UUID(uuidString: suffix) else { return key }
        if let mapped = map[old] {
            return Quicklink.entryIDPrefix + mapped.uuidString.lowercased()
        }
        // A quicklink that was skipped as a conflict has no local row to carry its alias.
        return nil
    }

    // MARK: - Commands

    private static func applyCustomCommands(
        _ commands: [CustomCommand], to core: AppCore, result: inout MigrationApplication
    ) -> Int {
        let existing = core.customCommands.commands
        var accepted: [CustomCommand] = []
        for command in commands {
            if let duplicate = existing.first(where: {
                $0.id == command.id
                    || normalized($0.name) == normalized(command.name)
            }) {
                if duplicate.id == command.id, normalized(duplicate.name) == normalized(command.name),
                    duplicate.command == command.command
                {
                    continue
                }
                result.conflicts.append(
                    String(
                        localized: "Custom command \(command.name) conflicts with an existing command; kept \(duplicate.name)."))
                continue
            }
            accepted.append(command)
        }
        let added = core.customCommands.add(contentsOf: accepted)
        if added > 0 { core.customCommandCoordinator.applyCustomCommandsPresence() }
        return added
    }

    // MARK: - Extensions

    private static func applyExtensions(
        _ extensions: [MigrationExtension], capabilities: Set<MigrationCapability>,
        to core: AppCore, result: inout MigrationApplication
    ) async {
        let enableSetting = capabilities.contains(.extensions)
        let wasEnabled = core.settings.extensionsEnabled
        if enableSetting { core.settings.extensionsEnabled = true }
        if !core.extensions.isEnabled { await core.extensions.setEnabled(true) }
        let report = await core.extensions.importAllFromLegacy(
            extensions.map(\.installed),
            supportRoots: Dictionary(
                uniqueKeysWithValues: extensions.compactMap { entry in
                    entry.supportRoot.map { (entry.installed.manifest.name, $0) }
                }))
        result.counts.extensions = report.installed.count
        result.counts.extensionData = report.dataAdopted.count
        if !report.failed.isEmpty {
            result.skipped.append(
                String(
                    localized: "Couldn't install \(report.failed.count) extensions: \(report.failed.joined(separator: ", "))."))
        }
        if !wasEnabled, !enableSetting { await core.extensions.setEnabled(false) }
    }

    private static func applyCapabilities(
        _ capabilities: Set<MigrationCapability>, to core: AppCore
    ) {
        let settings = core.settings
        if capabilities.contains(.snippets) { settings.snippetsEnabled = true }
        if capabilities.contains(.calendar) { settings.calendarEnabled = true }
        if capabilities.contains(.cameraPreview) { settings.cameraPreview = true }
        if capabilities.contains(.quickActions) { settings.quickActionsEnabled = true }
        if capabilities.contains(.customCommands) { settings.customCommandsEnabled = true }
        if capabilities.contains(.dictation) { settings.dictationEnabled = true }
        if capabilities.contains(.autoJoinMeetings) { settings.autoJoinMeetings = true }
        // `.extensions` is applied before installing, so the manager can stage candidates.
        if capabilities.contains(.extensions) { settings.extensionsEnabled = true }
    }

    // MARK: - Hotkeys

    private static func remapHotkeys(
        _ hotkeys: inout SettingsBackup.HotkeyBackup,
        quicklinkAliasMap: [UUID: UUID], snippetFilenames: [String: String]
    ) {
        if let links = hotkeys.quicklinks {
            var mapped: [String: HotKeyBinding] = [:]
            for (key, binding) in links {
                if let old = UUID(uuidString: key), let new = quicklinkAliasMap[old] {
                    mapped[new.uuidString.lowercased()] = binding
                } else if UUID(uuidString: key) == nil {
                    mapped[key] = binding
                }
            }
            hotkeys.quicklinks = mapped.isEmpty ? nil : mapped
        }
        if let snippets = hotkeys.snippets {
            var mapped: [String: HotKeyBinding] = [:]
            for (key, binding) in snippets {
                let stem =
                    (key as NSString).pathExtension.isEmpty
                    ? key
                    : (key as NSString).deletingPathExtension
                let target = snippetFilenames[stem] ?? key
                mapped[target] = binding
            }
            hotkeys.snippets = mapped.isEmpty ? nil : mapped
        }
    }

    // MARK: - Helpers

    private static func normalized(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
    }

    private static func appendUnique(_ existing: [String], _ incoming: [String]) -> [String] {
        var result = existing
        var seen = Set(result)
        for value in incoming where seen.insert(value).inserted { result.append(value) }
        return result
    }
}
