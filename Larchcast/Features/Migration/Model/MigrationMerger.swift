import Foundation

/// Merges source payloads field by field, keeping the first value on a conflict and naming every
/// conflict so the summary can show it. Pure and nonisolated so a suite exercises the real rules.
enum MigrationMerger {
    struct SourcePayload: Sendable {
        var source: MigrationSource
        var payload: MigrationPayload
    }

    static func merge(_ entries: [SourcePayload]) -> MigrationPayload {
        var merged = MigrationPayload()
        var settingsData: [String: Any] = [:]
        var settingsOwners: [String: String] = [:]
        var hotkeys: HotkeyMerge = HotkeyMerge()
        var aliasOwners: [String: (value: String, source: String)] = [:]
        var folderOwners: [String: (value: String, source: String)] = [:]
        var quicklinkNames: [String: (link: String, source: String)] = [:]
        var quicklinkLinks = Set<String>()
        var snippetNames: [String: (body: String, keyword: String?, source: String)] = [:]
        var noteKeys = Set<String>()
        var clipboardKeys = Set<String>()
        var extensionNames: [String: (extension: MigrationExtension, source: String)] = [:]
        var learningRanking: (value: [String: LauncherVisit], source: String)?
        var learningEmoji: (value: [FrequentEmoji], source: String)?
        var learningCalculator: (value: [CalcHistoryEntry], source: String)?
        var keychainItems: [String] = []

        func add(_ item: String, to list: inout [String]) {
            if !item.isEmpty, !list.contains(item) { list.append(item) }
        }

        for entry in entries {
            let source = entry.source
            let payload = entry.payload
            let sourceName = source.kind.displayName

            for item in payload.skipped { add(item, to: &merged.skipped) }
            for item in payload.conflicts { add(item, to: &merged.conflicts) }
            for item in payload.keychainItems where !item.isEmpty {
                add(item, to: &keychainItems)
            }
            merged.capabilitySwitches.formUnion(payload.capabilitySwitches)

            mergeSettings(
                payload.settings, source: sourceName, into: &settingsData, owners: &settingsOwners,
                conflicts: &merged.conflicts)
            if let incoming = payload.hotkeys {
                hotkeys.absorb(incoming, source: sourceName, conflicts: &merged.conflicts)
            }
            merged.customCommands = mergeCommands(
                merged.customCommands ?? [], payload.customCommands ?? [], source: sourceName,
                conflicts: &merged.conflicts)
                ?? merged.customCommands
            if let incoming = payload.quicklinks {
                var links = merged.quicklinks ?? []
                for link in incoming {
                    let name = normalized(link.quicklink.name)
                    let destination = link.quicklink.link.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !name.isEmpty, !destination.isEmpty else { continue }
                    if let existing = quicklinkNames[name] {
                        if existing.link != destination {
                            merged.conflicts.append(
                                String(
                                    localized: """
                                        Quicklink \(link.quicklink.name) conflicts between \
                                        \(existing.source) and \(sourceName); kept \(existing.source).
                                        """))
                        }
                        continue
                    }
                    guard quicklinkLinks.insert(destination).inserted else { continue }
                    quicklinkNames[name] = (destination, sourceName)
                    links.append(link)
                }
                merged.quicklinks = links
            }
            if let favorites = payload.favoriteApps {
                var values = merged.favoriteApps ?? []
                for key in favorites where !values.contains(key) { values.append(key) }
                merged.favoriteApps = values
            }
            if let items = payload.hiddenLauncherItems {
                var values = merged.hiddenLauncherItems ?? []
                for key in items where !values.contains(key) { values.append(key) }
                merged.hiddenLauncherItems = values
            }
            if let kinds = payload.hiddenLauncherKinds {
                var values = merged.hiddenLauncherKinds ?? []
                for key in kinds where !values.contains(key) { values.append(key) }
                merged.hiddenLauncherKinds = values
            }
            if let aliases = payload.launcherAliases {
                var values = merged.launcherAliases ?? [:]
                for (key, value) in aliases {
                    let cleaned = value.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !cleaned.isEmpty else { continue }
                    if let existing = aliasOwners[key] {
                        if existing.value != value {
                            merged.conflicts.append(
                                String(
                                    localized: """
                                        Alias for \(key) conflicts between \(existing.source) and \
                                        \(sourceName); kept \(existing.source).
                                        """))
                        }
                        continue
                    }
                    aliasOwners[key] = (value, sourceName)
                    values[key] = value
                }
                merged.launcherAliases = values
            }
            if let pinned = payload.pinnedEmoji {
                var values = merged.pinnedEmoji ?? []
                for glyph in pinned where !values.contains(glyph) { values.append(glyph) }
                merged.pinnedEmoji = values
            }
            if let snippets = payload.snippets {
                var values = merged.snippets ?? []
                for snippet in snippets {
                    let name = normalized(snippet.name)
                    let text = snippet.text.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !name.isEmpty, !text.isEmpty else { continue }
                    if let existing = snippetNames[name] {
                        if existing.body != snippet.text || existing.keyword != snippet.keyword {
                            merged.conflicts.append(
                                String(
                                    localized: """
                                        Snippet \(snippet.name) conflicts between \(existing.source) \
                                        and \(sourceName); kept \(existing.source).
                                        """))
                        }
                        continue
                    }
                    snippetNames[name] = (snippet.text, snippet.keyword, sourceName)
                    values.append(snippet)
                }
                merged.snippets = values
            }
            if let notes = payload.notes {
                var values = merged.notes ?? []
                for note in notes {
                    let key = normalized(note.title) + "\u{1F}" + note.body
                    guard !note.title.isEmpty, noteKeys.insert(key).inserted else { continue }
                    values.append(note)
                }
                merged.notes = values
            }
            if let clips = payload.clipboard {
                var values = merged.clipboard ?? []
                for clip in clips {
                    let key: String
                    switch clip.kind {
                    case .image:
                        key = "image:" + URL(fileURLWithPath: clip.imagePath ?? "").lastPathComponent
                    case .text, .file:
                        key = clip.kind.rawValue + ":" + (clip.text ?? "")
                    }
                    guard clipboardKeys.insert(key).inserted else { continue }
                    values.append(clip)
                }
                merged.clipboard = values
            }
            if let incoming = payload.learning {
                if let ranking = incoming.ranking, !ranking.isEmpty {
                    if let existing = learningRanking {
                        if existing.value != ranking {
                            merged.conflicts.append(
                                String(
                                    localized: """
                                        Launcher learning conflicts between \(existing.source) and \
                                        \(sourceName); kept \(existing.source).
                                        """))
                        }
                    } else {
                        learningRanking = (ranking, sourceName)
                        merged.learning = merged.learning ?? MigrationLearning()
                        merged.learning?.ranking = ranking
                    }
                }
                if let emoji = incoming.emoji, !emoji.isEmpty {
                    if let existing = learningEmoji {
                        if existing.value != emoji {
                            merged.conflicts.append(
                                String(
                                    localized: """
                                        Emoji usage conflicts between \(existing.source) and \
                                        \(sourceName); kept \(existing.source).
                                        """))
                        }
                    } else {
                        learningEmoji = (emoji, sourceName)
                        merged.learning = merged.learning ?? MigrationLearning()
                        merged.learning?.emoji = emoji
                    }
                }
                if let calculator = incoming.calculator, !calculator.isEmpty {
                    if let existing = learningCalculator {
                        if existing.value != calculator {
                            merged.conflicts.append(
                                String(
                                    localized: """
                                        Calculator history conflicts between \(existing.source) and \
                                        \(sourceName); kept \(existing.source).
                                        """))
                        }
                    } else {
                        learningCalculator = (calculator, sourceName)
                        merged.learning = merged.learning ?? MigrationLearning()
                        merged.learning?.calculator = calculator
                    }
                }
            }
            if let extensions = payload.extensions {
                var values = merged.extensions ?? []
                for candidate in extensions {
                    let name = candidate.installed.manifest.name
                    if let existing = extensionNames[name] {
                        if existing.extension.supportRoot == nil, candidate.supportRoot != nil {
                            if let index = values.firstIndex(where: {
                                $0.installed.manifest.name == name
                            }) {
                                values[index] = candidate
                            }
                            extensionNames[name] = (candidate, sourceName)
                        } else if existing.extension.installed.directory != candidate.installed.directory {
                            merged.conflicts.append(
                                String(
                                    localized: """
                                        Extension \(candidate.installed.title) exists in \
                                        \(existing.source) and \(sourceName); kept \(existing.source).
                                        """))
                        }
                        continue
                    }
                    extensionNames[name] = (candidate, sourceName)
                    values.append(candidate)
                }
                merged.extensions = values
            }
            if let folders = payload.customFolders {
                for (key, value) in [("snippets", folders.snippetsFolder), ("notes", folders.notesFolder)] {
                    guard let value else { continue }
                    let label = key == "snippets"
                        ? String(localized: "Snippets") : String(localized: "Notes")
                    if let existing = folderOwners[key] {
                        if existing.value != value {
                            merged.conflicts.append(
                                String(
                                    localized: """
                                        \(label) folder conflicts between \(existing.source) and \
                                        \(sourceName); kept \(existing.source).
                                        """))
                        }
                        continue
                    }
                    folderOwners[key] = (value, sourceName)
                    merged.customFolders = merged.customFolders ?? MigrationCustomFolders()
                    if key == "snippets" {
                        merged.customFolders?.snippetsFolder = value
                    } else {
                        merged.customFolders?.notesFolder = value
                    }
                }
            }
        }

        if !settingsData.isEmpty {
            if let data = try? JSONSerialization.data(
                withJSONObject: settingsData, options: [.sortedKeys]),
                let decoded = try? JSONDecoder().decode(SettingsBackup.SettingsData.self, from: data)
            {
                merged.settings = decoded
            }
        }
        merged.hotkeys = hotkeys.value
        merged.keychainItems = keychainItems
        return merged
    }

    // MARK: - Settings

    private static func mergeSettings(
        _ incoming: SettingsBackup.SettingsData?, source: String,
        into data: inout [String: Any], owners: inout [String: String], conflicts: inout [String]
    ) {
        guard let incoming,
            let encoded = try? JSONEncoder().encode(incoming),
            let object = try? JSONSerialization.jsonObject(with: encoded) as? [String: Any]
        else { return }
        for (key, value) in object.sorted(by: { $0.key < $1.key }) {
            if let owner = owners[key] {
                if canonical(data[key]) != canonical(value) {
                    conflicts.append(
                        String(
                            localized: """
                                Setting \(key) conflicts between \(owner) and \(source); kept \(owner).
                                """))
                }
                continue
            }
            owners[key] = source
            data[key] = value
        }
    }

    private static func canonical(_ value: Any?) -> Data? {
        guard let value, JSONSerialization.isValidJSONObject(["v": value]) else { return nil }
        return try? JSONSerialization.data(withJSONObject: ["v": value], options: [.sortedKeys])
    }

    // MARK: - Custom commands

    private static func mergeCommands(
        _ existing: [CustomCommand], _ incoming: [CustomCommand], source: String,
        conflicts: inout [String]
    ) -> [CustomCommand]? {
        guard !incoming.isEmpty || existing.isEmpty else { return existing }
        var values = existing
        for command in incoming {
            let name = normalized(command.name)
            if let duplicate = values.first(where: {
                normalized($0.name) == name || $0.id == command.id
            }) {
                if duplicate.id == command.id, normalized(duplicate.name) == name,
                    duplicate.command == command.command
                {
                    continue
                }
                conflicts.append(
                    String(
                        localized: """
                            Custom command \(command.name) conflicts with \(duplicate.name) from \
                            \(source); kept \(duplicate.name).
                            """))
                continue
            }
            values.append(command)
        }
        return values.isEmpty ? nil : values
    }

    // MARK: - Hotkeys

    private static func normalized(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
    }
}

/// Flattens and merges every hotkey action, refusing to overwrite an action or chord that is
/// already claimed (including by an earlier source).
private struct HotkeyMerge {
    private enum Slot: Hashable {
        case single(String)
        case map(String, String)
    }

    private struct Entry {
        let action: HotKeyAction
        let label: String
        let slot: Slot
        let binding: HotKeyBinding
    }

    private var bindings: [HotKeyAction: (binding: HotKeyBinding, source: String)] = [:]
    private var chordOwners: [HotKeyBinding: (action: HotKeyAction, source: String)] = [:]
    private var slots: [Slot: (binding: HotKeyBinding, source: String)] = [:]
    private var labels: [HotKeyAction: String] = [:]

    mutating func absorb(
        _ backup: SettingsBackup.HotkeyBackup, source: String, conflicts: inout [String]
    ) {
        for entry in Self.flatten(backup) {
            guard entry.label != "missing target" else { continue }
            if let existing = slots[entry.slot] {
                if existing.binding != entry.binding {
                    conflicts.append(
                        String(
                            localized: """
                                Shortcut for \(entry.label) conflicts between \(existing.source) and \
                                \(source); kept \(existing.source).
                                """))
                }
                continue
            }
            if existingForAction(entry.action) != nil { continue }
            if let owner = chordOwners[entry.binding], owner.action != entry.action {
                conflicts.append(
                    String(
                        localized: """
                            Shortcut for \(entry.label) from \(source) is already used by \
                            \(labels[owner.action] ?? "another action") from \(owner.source).
                            """))
                continue
            }
            slots[entry.slot] = (entry.binding, source)
            bindings[entry.action] = (entry.binding, source)
            chordOwners[entry.binding] = (entry.action, source)
            labels[entry.action] = entry.label
        }
    }

    private func existingForAction(_ action: HotKeyAction) -> HotKeyBinding? {
        bindings[action]?.binding
    }

    var value: SettingsBackup.HotkeyBackup? {
        guard !bindings.isEmpty else { return nil }
        var backup = SettingsBackup.HotkeyBackup()
        for (action, entry) in bindings {
            let binding = entry.binding
            switch action {
            case .togglePalette: backup.togglePalette = binding
            case .dictation: backup.dictation = binding
            case .command(let id):
                backup.commands = (backup.commands ?? [:]).merging([id.rawValue: binding]) { first, _ in first }
            case .app(let bundleID):
                backup.apps = (backup.apps ?? [:]).merging([bundleID: binding]) { first, _ in first }
            case .settingsPane(let bundleID):
                backup.panes = (backup.panes ?? [:]).merging([bundleID: binding]) { first, _ in first }
            case .customCommand(let id):
                backup.customCommands = (backup.customCommands ?? [:]).merging(
                    [id.uuidString.lowercased(): binding]) { first, _ in first }
            case .systemAction(let id):
                backup.systemActions = (backup.systemActions ?? [:]).merging(
                    [id.rawValue: binding]) { first, _ in first }
            case .windowCommand(let id):
                backup.windowCommands = (backup.windowCommands ?? [:]).merging(
                    [id.rawValue: binding]) { first, _ in first }
            case .quicklink(let id):
                backup.quicklinks = (backup.quicklinks ?? [:]).merging(
                    [id.uuidString.lowercased(): binding]) { first, _ in first }
            case .quickAction(let id):
                backup.quickActions = (backup.quickActions ?? [:]).merging(
                    [id.uuidString.lowercased(): binding]) { first, _ in first }
            case .appleShortcut(let id):
                backup.appleShortcuts = (backup.appleShortcuts ?? [:]).merging(
                    [id.uuidString.lowercased(): binding]) { first, _ in first }
            case .snippet(let id):
                backup.snippets = (backup.snippets ?? [:]).merging(
                    [URL(fileURLWithPath: id).lastPathComponent: binding]) { first, _ in first }
            case .extensionCommand(let entryID):
                backup.extensionCommands = (backup.extensionCommands ?? [:]).merging(
                    [entryID: binding]) { first, _ in first }
            case .windowLayout(let id):
                backup.windowLayouts = (backup.windowLayouts ?? [:]).merging(
                    [id.uuidString.lowercased(): binding]) { first, _ in first }
            case .windowRoom(let id):
                backup.windowRooms = (backup.windowRooms ?? [:]).merging(
                    [id.uuidString.lowercased(): binding]) { first, _ in first }
            case .customWindowSize(let id):
                backup.customWindowSizes = (backup.customWindowSizes ?? [:]).merging(
                    [id.uuidString.lowercased(): binding]) { first, _ in first }
            }
        }
        return backup
    }

    private static func flatten(_ backup: SettingsBackup.HotkeyBackup) -> [Entry] {
        var entries: [Entry] = []
        if let binding = backup.togglePalette {
            entries.append(.init(action: .togglePalette, label: "Launcher", slot: .single("togglePalette"), binding: binding))
        }
        if let binding = backup.dictation {
            entries.append(.init(action: .dictation, label: "Dictation", slot: .single("dictation"), binding: binding))
        }
        func add(
            _ map: [String: HotKeyBinding]?, _ group: String,
            action: (String) -> HotKeyAction?, label: (String) -> String
        ) {
            for (key, binding) in (map ?? [:]).sorted(by: { $0.key < $1.key }) {
                guard let resolved = action(key) else { continue }
                entries.append(
                    .init(
                        action: resolved, label: label(key),
                        slot: .map(group, key), binding: binding))
            }
        }
        add(backup.commands, "commands", action: { CommandID(rawValue: $0)?.hotKeyAction }, label: { "Command \($0)" })
        add(backup.apps, "apps", action: { .app(bundleID: $0) }, label: { "App \($0)" })
        add(backup.panes, "panes", action: { .settingsPane(bundleID: $0) }, label: { "Pane \($0)" })
        add(
            backup.customCommands, "customCommands",
            action: { UUID(uuidString: $0).map { .customCommand(id: $0) } },
            label: { "Custom command \($0)" })
        add(
            backup.systemActions, "systemActions",
            action: { SystemAction.ID(rawValue: $0).map { .systemAction(id: $0) } },
            label: { "System action \($0)" })
        add(
            backup.windowCommands, "windowCommands",
            action: { WindowCommand.ID(rawValue: $0).map { .windowCommand(id: $0) } },
            label: { "Window command \($0)" })
        add(
            backup.quicklinks, "quicklinks",
            action: { UUID(uuidString: $0).map { .quicklink(id: $0) } },
            label: { "Quicklink \($0)" })
        add(
            backup.quickActions, "quickActions",
            action: { UUID(uuidString: $0).map { .quickAction(id: $0) } },
            label: { "Quick Action \($0)" })
        add(
            backup.appleShortcuts, "appleShortcuts",
            action: { UUID(uuidString: $0).map { .appleShortcut(id: $0) } },
            label: { "Apple Shortcut \($0)" })
        add(
            backup.snippets, "snippets",
            action: { .snippet(id: $0) },
            label: { "Snippet \($0)" })
        add(
            backup.extensionCommands, "extensionCommands",
            action: { .extensionCommand(entryID: $0) },
            label: { "Extension command \($0)" })
        add(
            backup.windowLayouts, "windowLayouts",
            action: { UUID(uuidString: $0).map { .windowLayout(id: $0) } },
            label: { "Window layout \($0)" })
        add(
            backup.windowRooms, "windowRooms",
            action: { UUID(uuidString: $0).map { .windowRoom(id: $0) } },
            label: { "Window room \($0)" })
        add(
            backup.customWindowSizes, "customWindowSizes",
            action: { UUID(uuidString: $0).map { .customWindowSize(id: $0) } },
            label: { "Custom window size \($0)" })
        return entries
    }
}
