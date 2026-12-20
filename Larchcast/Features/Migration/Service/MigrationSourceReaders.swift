import Foundation

/// Dispatches one discovered source to its reader. All readers are read-only toward the source.
enum MigrationReaders {
    static func read(
        source: MigrationSource,
        passphrase: String?,
        workspace: URL,
        spelling: HotKeySpelling
    ) throws -> MigrationPayload {
        switch source.kind {
        case .tinycast, .pipcast:
            return try MigrationLiveReader.read(
                source: source, workspace: workspace, spelling: spelling)
        case .raycast:
            return try RaycastMigrationReader.read(
                source: source, passphrase: passphrase, workspace: workspace)
        case .alfred:
            return try AlfredMigrationReader.read(source: source)
        case .backup:
            return try BackupMigrationReader.read(source: source, workspace: workspace)
        }
    }
}

enum RaycastMigrationReader {
    static func read(
        source: MigrationSource, passphrase: String?, workspace: URL
    ) throws -> MigrationPayload {
        var payload = MigrationPayload()
        if let export = source.files.first(where: { $0.pathExtension.lowercased() == "rayconfig" }) {
            guard let passphrase, !passphrase.isEmpty else {
                throw MigrationError.missingPassphrase(export)
            }
            let result = try RaycastImportReader.read(file: export, passphrase: passphrase)
            payload.settings = result.backup.settings
            payload.hotkeys = result.backup.hotkeys
            payload.favoriteApps = result.backup.favoriteApps
            payload.launcherAliases = result.backup.launcherAliases
            payload.pinnedEmoji = result.backup.pinnedEmoji
            payload.customCommands = result.backup.customCommands
            payload.quicklinks = result.backup.quicklinks?.map {
                MigrationQuicklink(quicklink: $0, alias: nil)
            }
            payload.snippets = result.snippets.isEmpty ? nil : result.snippets
            if !result.clipboard.isEmpty {
                let images = workspace.appendingPathComponent("raycast-images", isDirectory: true)
                try? FileManager.default.createDirectory(at: images, withIntermediateDirectories: true)
                var items: [ClipboardItem] = []
                for item in result.clipboard {
                    if item.kind == .image {
                        guard let sourcePath = item.imagePath,
                            let staged = stageImage(
                                from: URL(filePath: sourcePath), into: images)
                        else { continue }
                        items.append(
                            ClipboardItem(
                                id: item.id, kind: .image, text: nil, imagePath: staged.path,
                                createdAt: item.createdAt, sourceBundleID: item.sourceBundleID,
                                pinnedAt: item.pinnedAt))
                    } else {
                        items.append(item)
                    }
                }
                payload.clipboard = items.isEmpty ? nil : items
            }
            let skipped = result.skipped
            let shortcutCount =
                skipped.unsupported + skipped.unsupportedWindows + skipped.unavailableApps
                + skipped.duplicates
            if shortcutCount > 0 {
                payload.skipped.append(
                    String(
                        localized: "Skipped \(shortcutCount) Raycast shortcuts that don't map."))
            }
            if skipped.unsupportedHyperKey {
                payload.skipped.append(String(localized: "Skipped the Raycast hyper key."))
            }
            if result.missingImages > 0 {
                payload.skipped.append(
                    String(
                        localized: "Skipped \(result.missingImages) clipboard images that are missing."))
            }
        }

        // Extension roots and the script folder carry no passphrase.
        var extensions: [MigrationExtension] = []
        var commands: [CustomCommand] = payload.customCommands ?? []
        for directory in source.directories {
            if directory.lastPathComponent == "script-commands" {
                commands.append(contentsOf: RaycastScriptImport.scan(directory: directory))
                continue
            }
            for installed in MigrationExtensionReader.installedExtensions(in: directory) {
                if extensions.contains(where: { $0.installed.manifest.name == installed.manifest.name })
                {
                    continue
                }
                extensions.append(
                    MigrationExtension(installed: installed, supportRoot: nil))
            }
        }
        if !extensions.isEmpty { payload.extensions = extensions }
        if !commands.isEmpty { payload.customCommands = commands }
        return payload
    }

    private static func stageImage(from source: URL, into directory: URL) -> URL? {
        guard FileManager.default.fileExists(atPath: source.path) else { return nil }
        let destination = directory.appendingPathComponent(source.lastPathComponent)
        if FileManager.default.fileExists(atPath: destination.path) { return destination }
        guard (try? FileManager.default.copyItem(at: source, to: destination)) != nil else {
            return nil
        }
        return destination
    }
}

enum AlfredMigrationReader {
    static func read(source: MigrationSource) throws -> MigrationPayload {
        guard let package = source.directories.first else {
            throw AlfredImportError.notAlfredPackage
        }
        let result = try AlfredPreferencesReader.read(package: package)
        var payload = MigrationPayload()
        var settings = SettingsBackup.SettingsData()
        if let scopes = result.searchScopes {
            settings.searchScopes = scopes
            payload.settings = settings
        }
        var hotkeys = SettingsBackup.HotkeyBackup()
        if let palette = result.paletteHotkey { hotkeys.togglePalette = palette }
        if let clipboard = result.clipboardHotkey {
            hotkeys.commands = [CommandID.clipboardHistory.rawValue: clipboard]
        }
        if let hotkeysValue = valueOrNil(hotkeys) { payload.hotkeys = hotkeysValue }
        payload.snippets = result.snippets.isEmpty ? nil : result.snippets
        if !result.quicklinks.isEmpty {
            var aliases: [String: String] = [:]
            for entry in result.quicklinks {
                if let alias = entry.alias {
                    aliases["quicklink:\(entry.quicklink.id.uuidString.lowercased())"] = alias
                }
            }
            payload.quicklinks = result.quicklinks.map {
                MigrationQuicklink(quicklink: $0.quicklink, alias: $0.alias)
            }
            if !aliases.isEmpty { payload.launcherAliases = aliases }
        }
        if !result.commands.isEmpty {
            payload.customCommands = result.commands.map(\.command)
            var commandHotkeys: [String: HotKeyBinding] = [:]
            for entry in result.commands {
                if let hotkey = entry.hotkey {
                    commandHotkeys[entry.command.id.uuidString.lowercased()] = hotkey
                }
            }
            if !commandHotkeys.isEmpty {
                var combined = payload.hotkeys ?? SettingsBackup.HotkeyBackup()
                combined.customCommands = commandHotkeys
                payload.hotkeys = combined
            }
        }
        if result.skippedWorkflows > 0 {
            payload.skipped.append(
                String(
                    localized: "Skipped \(result.skippedWorkflows) Alfred workflows that can't run here."))
        }
        for folder in result.skippedSearches {
            payload.skipped.append(
                String(localized: "Skipped Alfred search “\(folder)”; its URL isn't known."))
        }
        return payload
    }

    private static func valueOrNil(_ hotkeys: SettingsBackup.HotkeyBackup) -> SettingsBackup.HotkeyBackup? {
        hotkeys.togglePalette != nil || hotkeys.dictation != nil || hotkeys.commands != nil
            || hotkeys.apps != nil || hotkeys.panes != nil || hotkeys.customCommands != nil
            || hotkeys.systemActions != nil || hotkeys.windowCommands != nil
            || hotkeys.quicklinks != nil || hotkeys.quickActions != nil
            || hotkeys.appleShortcuts != nil || hotkeys.snippets != nil
            || hotkeys.extensionCommands != nil || hotkeys.windowLayouts != nil
            || hotkeys.windowRooms != nil || hotkeys.customWindowSizes != nil
            ? hotkeys : nil
    }
}

enum BackupMigrationReader {
    static func read(source: MigrationSource, workspace: URL) throws -> MigrationPayload {
        guard let file = source.files.first else {
            throw MigrationError.corruptSource(source.label)
        }
        let extracted = workspace.appendingPathComponent(
            "backup-\(abs(source.id.hashValue))", isDirectory: true)
        try? FileManager.default.removeItem(at: extracted)
        do {
            try BackupArchive.open(file: file, into: extracted)
        } catch {
            throw MigrationError.corruptSource(source.label)
        }
        let bundle = BackupBundle(root: extracted)
        guard let manifestData = try? Data(contentsOf: bundle.manifestURL),
            let manifest = try? JSONDecoder().decode(BackupManifest.self, from: manifestData)
        else { throw MigrationError.corruptSource(source.label) }
        let expectedFormat = file.pathExtension.lowercased() == "larchcast" ? 2 : 1
        guard manifest.format == expectedFormat else {
            throw MigrationError.corruptSource(source.label)
        }

        var payload = MigrationPayload()
        var hotkeys = SettingsBackup.HotkeyBackup()
        let categories = manifest.categories
        for category in SettingsBackup.sliceCategories where categories.contains(category) {
            guard let slice = SettingsBackup.read(category, from: bundle) else { continue }
            switch category {
            case .configuration:
                payload.settings = slice.settings
                if let value = slice.hotkeys { mergeHotkeys(value, into: &hotkeys) }
                payload.favoriteApps = slice.favoriteApps
                payload.hiddenLauncherItems = slice.hiddenLauncherItems
                payload.hiddenLauncherKinds = slice.hiddenLauncherKinds
                payload.launcherAliases = slice.launcherAliases
                payload.pinnedEmoji = slice.pinnedEmoji
            case .quicklinks:
                payload.quicklinks = slice.quicklinks?.map {
                    MigrationQuicklink(quicklink: $0, alias: nil)
                }
                if let value = slice.hotkeys { mergeHotkeys(value, into: &hotkeys) }
            case .customCommands:
                payload.customCommands = slice.customCommands
                if let value = slice.hotkeys { mergeHotkeys(value, into: &hotkeys) }
            case .windowManagement:
                let count =
                    (slice.windowLayouts?.count ?? 0) + (slice.windowRooms?.count ?? 0)
                    + (slice.customWindowSizes?.count ?? 0)
                if count > 0 {
                    payload.skipped.append(
                        String(
                            localized: "Skipped \(count) window layouts, rooms or sizes in \(source.label)."))
                }
            default:
                break
            }
        }
        if let value = valueOrNil(hotkeys) { payload.hotkeys = value }

        if categories.contains(.snippets) {
            let documents = bundle.documents(in: bundle.snippetsDirectory, extension: "md")
            let snippets = documents.compactMap { document -> Snippet? in
                do {
                    return try SnippetMarkdownSerializer.parse(
                        content: document.contents,
                        fileURL: bundle.snippetsDirectory.appendingPathComponent(document.name))
                } catch {
                    payload.skipped.append(
                        String(localized: "Snippet \(document.name) couldn't be read."))
                    return nil
                }
            }
            if !snippets.isEmpty { payload.snippets = snippets }
        }
        if categories.contains(.notes) {
            let documents = bundle.documents(in: bundle.notesDirectory, extension: "md")
            let notes = documents.map {
                MigrationNote(
                    title: ($0.name as NSString).deletingPathExtension, body: $0.contents)
            }
            if !notes.isEmpty { payload.notes = notes }
        }
        if categories.contains(.clipboard) {
            var items: [ClipboardItem] = []
            var missing = 0
            for item in bundle.clipboardItems() {
                switch item.kind {
                case .text:
                    guard let text = item.text else { continue }
                    items.append(
                        ClipboardItem(
                            id: UUID(), kind: .text, text: text, imagePath: nil,
                            createdAt: item.createdAt, sourceBundleID: item.sourceBundleID,
                            pinnedAt: item.pinnedAt))
                case .image:
                    guard let name = item.imageName,
                        let url = bundle.clipboardImageURL(named: name)
                    else {
                        missing += 1
                        continue
                    }
                    items.append(
                        ClipboardItem(
                            id: UUID(), kind: .image, text: nil, imagePath: url.path,
                            createdAt: item.createdAt, sourceBundleID: item.sourceBundleID,
                            pinnedAt: item.pinnedAt))
                case .file:
                    guard let path = item.text, FileManager.default.fileExists(atPath: path)
                    else {
                        missing += 1
                        continue
                    }
                    items.append(
                        ClipboardItem(
                            id: UUID(), kind: .file, text: path, imagePath: nil,
                            createdAt: item.createdAt, sourceBundleID: item.sourceBundleID,
                            pinnedAt: item.pinnedAt))
                }
            }
            if missing > 0 {
                payload.skipped.append(
                    String(
                        localized: "Skipped \(missing) clipboard items whose files are missing."))
            }
            if !items.isEmpty { payload.clipboard = items }
        }
        if categories.contains(.learning) {
            var learning = MigrationLearning()
            learning.ranking = bundle.decodeLearning(.ranking, as: [String: LauncherVisit].self)
            learning.emoji = bundle.decodeLearning(.emoji, as: [FrequentEmoji].self)
            learning.calculator = bundle.decodeLearning(.calculator, as: [CalcHistoryEntry].self)
            if learning.ranking != nil || learning.emoji != nil || learning.calculator != nil {
                payload.learning = learning
            }
        }
        return payload
    }

    private static func mergeHotkeys(_ incoming: SettingsBackup.HotkeyBackup, into base: inout SettingsBackup.HotkeyBackup) {
        func fill(_ current: inout [String: HotKeyBinding]?, _ extra: [String: HotKeyBinding]?) {
            guard let extra else { return }
            var map = current ?? [:]
            for (key, value) in extra where map[key] == nil { map[key] = value }
            current = map.isEmpty ? nil : map
        }
        if base.togglePalette == nil { base.togglePalette = incoming.togglePalette }
        if base.dictation == nil { base.dictation = incoming.dictation }
        fill(&base.commands, incoming.commands)
        fill(&base.apps, incoming.apps)
        fill(&base.panes, incoming.panes)
        fill(&base.customCommands, incoming.customCommands)
        fill(&base.systemActions, incoming.systemActions)
        fill(&base.windowCommands, incoming.windowCommands)
        fill(&base.quicklinks, incoming.quicklinks)
        fill(&base.quickActions, incoming.quickActions)
        fill(&base.appleShortcuts, incoming.appleShortcuts)
        fill(&base.snippets, incoming.snippets)
        fill(&base.extensionCommands, incoming.extensionCommands)
        fill(&base.windowLayouts, incoming.windowLayouts)
        fill(&base.windowRooms, incoming.windowRooms)
        fill(&base.customWindowSizes, incoming.customWindowSizes)
    }

    private static func valueOrNil(_ hotkeys: SettingsBackup.HotkeyBackup) -> SettingsBackup.HotkeyBackup? {
        hotkeys.togglePalette != nil || hotkeys.dictation != nil || hotkeys.commands != nil
            || hotkeys.apps != nil || hotkeys.panes != nil || hotkeys.customCommands != nil
            || hotkeys.systemActions != nil || hotkeys.windowCommands != nil
            || hotkeys.quicklinks != nil || hotkeys.quickActions != nil
            || hotkeys.appleShortcuts != nil || hotkeys.snippets != nil
            || hotkeys.extensionCommands != nil || hotkeys.windowLayouts != nil
            || hotkeys.windowRooms != nil || hotkeys.customWindowSizes != nil
            ? hotkeys : nil
    }
}
