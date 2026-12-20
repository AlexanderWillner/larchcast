import Foundation
import SQLite3

/// Reads live Tinycast and Pipcast data without writing to the source: SQLite databases are copied
/// into the migration workspace before they are opened, and the originals stay untouched.
enum MigrationLiveReader {
    static func read(
        source: MigrationSource,
        workspace: URL,
        spelling: HotKeySpelling
    ) throws -> MigrationPayload {
        var payload = MigrationPayload()
        let support = source.directories.first { directory in
            FileManager.default.fileExists(atPath: directory.path)
        }
        var settingsData: SettingsBackup.SettingsData?
        var settingsFileData: Data?
        if let settingsURL = source.files.first(where: { $0.lastPathComponent == "settings.json" }),
            let data = try? Data(contentsOf: settingsURL)
        {
            settingsFileData = data
            do {
                let live = try MigrationLiveSettings.read(data, spelling: spelling)
                settingsData = live.settings
                payload.hotkeys = live.hotkeys
                payload.launcherAliases = live.launcherAliases
                payload.hiddenLauncherItems = live.hiddenItems
                payload.skipped.append(contentsOf: live.skipped)
                let legacyRoots = legacyRoots(for: source, support: support)
                payload.customFolders = resolveCustomFolders(
                    snippets: live.snippetsFolder, notes: live.notesFolder,
                    legacyRoots: legacyRoots, source: source, payload: &payload)
                payload.capabilitySwitches.formUnion(
                    Self.capabilities(inSettingsData: data))
            } catch {
                payload.skipped.append(
                    String(
                        localized: "Couldn't read settings.json from \(source.label)."))
            }
        }
        // Default data folders migrate even without a readable settings file.
        if payload.customFolders?.snippetsFolder == nil {
            payload.snippets = readSnippets(
                from: support?.appendingPathComponent("Snippets"),
                payload: &payload)
        }
        if payload.customFolders?.notesFolder == nil {
            payload.notes = readNotes(
                from: support?.appendingPathComponent("Notes"),
                payload: &payload)
        }

        for prefsURL in source.files where prefsURL.pathExtension.lowercased() == "plist" {
            guard let data = try? Data(contentsOf: prefsURL) else { continue }
            do {
                let prefs = try MigrationPreferencesPlist.read(data)
                payload.favoriteApps = mergeUnique(payload.favoriteApps, prefs.favoriteApps)
                payload.launcherAliases = mergeMaps(
                    payload.launcherAliases, prefs.launcherAliases)
                payload.hiddenLauncherItems = mergeUnique(
                    payload.hiddenLauncherItems, prefs.hiddenItems)
                payload.hiddenLauncherKinds = mergeUnique(
                    payload.hiddenLauncherKinds, prefs.hiddenKinds)
                payload.hotkeys = MigrationPreferencesPlist.merging(payload.hotkeys, prefs.hotkeys)
                payload.capabilitySwitches.formUnion(prefs.capabilities)
            } catch {
                payload.skipped.append(
                    String(localized: "Couldn't read preferences from \(source.label)."))
            }
        }
        payload.settings = settingsData
        payload.keychainItems = MigrationKeychainHints.hints(settingsJSON: settingsFileData)

        if let support {
            let sourceDirectory = try workspaceDirectory(for: source, workspace: workspace)
            payload.quicklinks = readQuicklinks(from: support, into: sourceDirectory, payload: &payload)
            payload.clipboard = readClipboard(from: support, into: sourceDirectory, payload: &payload)
            payload.pinnedEmoji = readPinnedEmoji(from: support, payload: &payload)
            payload.learning = readLearning(from: support, payload: &payload)
            payload.extensions = readExtensions(
                from: support, source: source, payload: &payload)
        }
        return payload
    }

    // MARK: - Custom folders

    private static func legacyRoots(for source: MigrationSource, support: URL?) -> [URL] {
        var roots: [URL] = support.map { [$0] } ?? []
        for file in source.files where file.lastPathComponent == "settings.json" {
            roots.append(file.deletingLastPathComponent())
        }
        return roots.map { $0.standardizedFileURL.resolvingSymlinksInPath() }
    }

    private static func isInsideLegacyRoot(_ url: URL, roots: [URL]) -> Bool {
        let path = url.standardizedFileURL.resolvingSymlinksInPath().path
        for root in roots {
            let rootPath = root.path
            if path == rootPath || path.hasPrefix(rootPath + "/") { return true }
        }
        return false
    }

    private static func resolveCustomFolders(
        snippets: String?, notes: String?, legacyRoots: [URL], source: MigrationSource,
        payload: inout MigrationPayload
    ) -> MigrationCustomFolders? {
        var folders = MigrationCustomFolders()
        if let raw = snippets {
            let url = expand(raw)
            if isInsideLegacyRoot(url, roots: legacyRoots) {
                payload.skipped.append(
                    String(localized: "\(source.label)'s Snippets folder is inside its data folder; its files were copied instead."))
            } else if AppPaths.isFolderPath(raw), FileManager.default.fileExists(atPath: url.path) {
                folders.snippetsFolder = raw
            }
        }
        if let raw = notes {
            let url = expand(raw)
            if isInsideLegacyRoot(url, roots: legacyRoots) {
                payload.skipped.append(
                    String(localized: "\(source.label)'s Notes folder is inside its data folder; its files were copied instead."))
            } else if AppPaths.isFolderPath(raw), FileManager.default.fileExists(atPath: url.path) {
                folders.notesFolder = raw
            }
        }
        return folders.snippetsFolder == nil && folders.notesFolder == nil ? nil : folders
    }

    // MARK: - Files

    private static func readSnippets(from directory: URL?, payload: inout MigrationPayload) -> [Snippet]? {
        guard let directory, let names = try? FileManager.default.contentsOfDirectory(atPath: directory.path)
        else { return nil }
        let files =
            names.filter { ($0 as NSString).pathExtension.lowercased() == "md" }
            .compactMap { name -> Snippet? in
                let url = directory.appendingPathComponent(name)
                guard let content = try? String(contentsOf: url, encoding: .utf8) else {
                    payload.skipped.append(
                        String(localized: "Snippet \(name) couldn't be read."))
                    return nil
                }
                do {
                    return try SnippetMarkdownSerializer.parse(content: content, fileURL: url)
                } catch {
                    payload.skipped.append(
                        String(localized: "Snippet \(name) couldn't be read."))
                    return nil
                }
            }
        return files.isEmpty ? nil : files
    }

    private static func readNotes(from directory: URL?, payload: inout MigrationPayload) -> [MigrationNote]? {
        guard let directory, let names = try? FileManager.default.contentsOfDirectory(atPath: directory.path)
        else { return nil }
        let notes =
            names.sorted().filter { ($0 as NSString).pathExtension.lowercased() == "md" }
            .compactMap { name -> MigrationNote? in
                let url = directory.appendingPathComponent(name)
                guard let body = try? String(contentsOf: url, encoding: .utf8) else {
                    payload.skipped.append(
                        String(localized: "Note \(name) couldn't be read."))
                    return nil
                }
                return MigrationNote(
                    title: (name as NSString).deletingPathExtension, body: body)
            }
        return notes.isEmpty ? nil : notes
    }

    private static func readPinnedEmoji(from support: URL, payload: inout MigrationPayload) -> [String]? {
        let url = support.appendingPathComponent("emoji-pinned.json")
        guard let data = try? Data(contentsOf: url) else { return nil }
        do {
            let glyphs = try JSONDecoder().decode([String].self, from: data)
            return glyphs.isEmpty ? nil : glyphs
        } catch {
            payload.skipped.append(String(localized: "Couldn't read pinned emoji."))
            return nil
        }
    }

    private static func readLearning(from support: URL, payload: inout MigrationPayload) -> MigrationLearning? {
        var learning = MigrationLearning()
        let decoder = JSONDecoder()
        func decode<Value: Decodable>(_ name: String, as type: Value.Type) -> Value? {
            let url = support.appendingPathComponent(name)
            guard let data = try? Data(contentsOf: url) else { return nil }
            do { return try decoder.decode(Value.self, from: data) } catch {
                payload.skipped.append(String(localized: "Couldn't read \(name)."))
                return nil
            }
        }
        learning.ranking = decode("launcher-ranking.json", as: [String: LauncherVisit].self)
        learning.emoji = decode("emoji-frequency.json", as: [FrequentEmoji].self)
        learning.calculator = decode("calculator-history.json", as: [CalcHistoryEntry].self)
        return learning.ranking == nil && learning.emoji == nil && learning.calculator == nil
            ? nil : learning
    }

    // MARK: - SQLite

    private static func workspaceDirectory(for source: MigrationSource, workspace: URL) throws -> URL {
        let directory = workspace.appendingPathComponent(
            "source-\(abs(source.id.hashValue))", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    /// Copies the database and any WAL sidecars, so opening the copy cannot write to the source.
    private static func copyDatabase(named name: String, from support: URL, into directory: URL) -> URL? {
        let fileManager = FileManager.default
        let source = support.appendingPathComponent(name)
        guard fileManager.fileExists(atPath: source.path) else { return nil }
        let destination = directory.appendingPathComponent(name)
        do {
            try? fileManager.removeItem(at: destination)
            try fileManager.copyItem(at: source, to: destination)
            for suffix in ["-wal", "-shm"] {
                let sidecar = support.appendingPathComponent(name + suffix)
                if fileManager.fileExists(atPath: sidecar.path) {
                    let target = directory.appendingPathComponent(name + suffix)
                    try? fileManager.removeItem(at: target)
                    try fileManager.copyItem(at: sidecar, to: target)
                }
            }
            return destination
        } catch {
            return nil
        }
    }

    private static func readQuicklinks(
        from support: URL, into directory: URL, payload: inout MigrationPayload
    ) -> [MigrationQuicklink]? {
        guard let db = copyDatabase(named: "quicklinks.sqlite3", from: support, into: directory)
        else { return nil }
        guard let links = MigrationSQLite.quicklinks(in: db) else {
            payload.skipped.append(String(localized: "Couldn't read quicklinks."))
            return nil
        }
        return links.isEmpty ? nil : links.map { MigrationQuicklink(quicklink: $0, alias: nil) }
    }

    private static func readClipboard(
        from support: URL, into directory: URL, payload: inout MigrationPayload
    ) -> [ClipboardItem]? {
        guard let db = copyDatabase(named: "clipboard.sqlite3", from: support, into: directory)
        else { return nil }
        let imagesStaging = directory.appendingPathComponent("images", isDirectory: true)
        try? FileManager.default.createDirectory(at: imagesStaging, withIntermediateDirectories: true)
        var items: [ClipboardItem] = []
        var missing = 0
        let complete = ClipboardStore.forEachStoredItem(inDatabaseAt: db) { item in
            switch item.kind {
            case .text:
                let text = item.text ?? ""
                if !text.isEmpty {
                    items.append(
                        ClipboardItem(
                            id: item.id, kind: .text, text: text, imagePath: nil,
                            createdAt: item.createdAt, sourceBundleID: item.sourceBundleID,
                            pinnedAt: item.pinnedAt))
                }
            case .image:
                guard let sourceImage = imageURL(for: item, support: support),
                    copyImage(sourceImage, named: sourceImage.lastPathComponent, into: imagesStaging)
                else {
                    missing += 1
                    return
                }
                items.append(
                    ClipboardItem(
                        id: item.id, kind: .image, text: nil,
                        imagePath: imagesStaging.appendingPathComponent(
                            sourceImage.lastPathComponent).path,
                        createdAt: item.createdAt, sourceBundleID: item.sourceBundleID,
                        pinnedAt: item.pinnedAt))
            case .file:
                guard let path = item.text, FileManager.default.fileExists(atPath: path) else {
                    missing += 1
                    return
                }
                items.append(
                    ClipboardItem(
                        id: item.id, kind: .file, text: path, imagePath: nil,
                        createdAt: item.createdAt, sourceBundleID: item.sourceBundleID,
                        pinnedAt: item.pinnedAt))
            }
        }
        if !complete {
            payload.skipped.append(String(localized: "Couldn't read clipboard history."))
        }
        if missing > 0 {
            payload.skipped.append(
                String(localized: "Skipped \(missing) clipboard items whose files are missing."))
        }
        return items.isEmpty ? nil : items
    }

    private static func imageURL(for item: ClipboardItem, support: URL) -> URL? {
        let fileManager = FileManager.default
        if let path = item.imagePath, fileManager.fileExists(atPath: path) {
            return URL(filePath: path)
        }
        guard let name = item.imagePath.map({ URL(filePath: $0).lastPathComponent }),
            !name.isEmpty
        else { return nil }
        let candidate = support.appendingPathComponent("images").appendingPathComponent(name)
        return fileManager.fileExists(atPath: candidate.path) ? candidate : nil
    }

    private static func copyImage(_ source: URL, named name: String, into directory: URL) -> Bool {
        let destination = directory.appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: destination.path) { return true }
        return (try? FileManager.default.copyItem(at: source, to: destination)) != nil
    }

    // MARK: - Extensions

    private static func readExtensions(
        from support: URL, source: MigrationSource, payload: inout MigrationPayload
    ) -> [MigrationExtension]? {
        let root = support.appendingPathComponent("extensions", isDirectory: true)
        guard FileManager.default.fileExists(atPath: root.path) else { return nil }
        let candidates = MigrationExtensionReader.installedExtensions(in: root)
        guard !candidates.isEmpty else { return nil }
        let supportRoot = support
        return candidates.map { MigrationExtension(installed: $0, supportRoot: supportRoot) }
    }

    // MARK: - Capabilities and merge helpers

    private static func capabilities(inSettingsData data: Data) -> Set<MigrationCapability> {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return []
        }
        let values: [String: Any]
        if let nested = object["settings"] as? [String: Any] {
            values = object.merging(nested) { current, _ in current }
        } else {
            values = object
        }
        var result = Set<MigrationCapability>()
        let switches: [(AppSettingsKey, MigrationCapability)] = [
            (.snippetsEnabled, .snippets), (.extensionsEnabled, .extensions),
            (.calendarEnabled, .calendar), (.cameraPreview, .cameraPreview),
            (.quickActionsEnabled, .quickActions), (.dictationEnabled, .dictation),
            (.autoJoinMeetings, .autoJoinMeetings),
            (.customCommandsEnabled, .customCommands),
        ]
        for (key, capability) in switches where values[key.rawValue] as? Bool == true {
            result.insert(capability)
        }
        return result
    }

    private static func expand(_ path: String) -> URL {
        URL(filePath: (path as NSString).expandingTildeInPath, directoryHint: .isDirectory)
            .standardizedFileURL
    }

    private static func mergeUnique(_ base: [String]?, _ extra: [String]?) -> [String]? {
        guard var values = base else { return extra }
        guard let extra else { return values }
        for value in extra where !values.contains(value) { values.append(value) }
        return values
    }

    private static func mergeMaps(
        _ base: [String: String]?, _ extra: [String: String]?
    ) -> [String: String]? {
        guard var values = base else { return extra }
        guard let extra else { return values }
        for (key, value) in extra where values[key] == nil { values[key] = value }
        return values
    }
}

/// Read-only SQLite access for legacy databases copied into the workspace.
enum MigrationSQLite {
    private static let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

    static func quicklinks(in url: URL) -> [Quicklink]? {
        var db: OpaquePointer?
        guard sqlite3_open_v2(url.path, &db, SQLITE_OPEN_READWRITE, nil) == SQLITE_OK else {
            sqlite3_close_v2(db)
            return nil
        }
        defer { sqlite3_close_v2(db) }
        var stmt: OpaquePointer?
        let sql = """
            SELECT id, name, link, open_with, icon, is_enabled, in_root_search, pinned_at, created_at
            FROM quicklinks ORDER BY created_at ASC
            """
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return nil }
        defer { sqlite3_finalize(stmt) }
        var links: [Quicklink] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            guard let id = string(stmt, 0).flatMap(UUID.init(uuidString:)),
                let name = string(stmt, 1), let link = string(stmt, 2)
            else { continue }
            let pinned = sqlite3_column_type(stmt, 7) == SQLITE_NULL
                ? nil : Date(timeIntervalSince1970: sqlite3_column_double(stmt, 7))
            let created = Date(timeIntervalSince1970: sqlite3_column_double(stmt, 8))
            let value = Quicklink(
                id: id, name: name, link: link, openWithBundleID: string(stmt, 3),
                iconSymbol: string(stmt, 4), isEnabled: sqlite3_column_int(stmt, 5) != 0,
                showsInRootSearch: sqlite3_column_int(stmt, 6) != 0, pinnedAt: pinned,
                createdAt: created)
            links.append(value)
        }
        return links
    }

    private static func string(_ stmt: OpaquePointer?, _ index: Int32) -> String? {
        guard let pointer = sqlite3_column_text(stmt, index) else { return nil }
        return String(cString: pointer)
    }
}

/// Scans extension folders without changing permissions in the source tree.
enum MigrationExtensionReader {
    static func installedExtensions(in root: URL) -> [InstalledExtension] {
        let entries =
            (try? FileManager.default.contentsOfDirectory(
                at: root, includingPropertiesForKeys: [.isDirectoryKey, .addedToDirectoryDateKey],
                options: [.skipsHiddenFiles])) ?? []
        var seen = Set<String>()
        return
            entries
            .compactMap { directory -> InstalledExtension? in
                guard
                    let isDirectory = try? directory.resourceValues(forKeys: [.isDirectoryKey])
                        .isDirectory, isDirectory,
                    let manifest = try? ExtensionManifest.load(directory: directory),
                    manifest.supportsMacOS,
                    manifest.commands.contains(where: { command in
                        FileManager.default.fileExists(
                            atPath: directory.appendingPathComponent("\(command.name).js").path)
                    })
                else { return nil }
                let added = try? directory.resourceValues(
                    forKeys: [.addedToDirectoryDateKey]).addedToDirectoryDate
                return InstalledExtension(
                    manifest: manifest, directory: directory, installedAt: added)
            }
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
            .filter { seen.insert($0.manifest.name).inserted }
    }
}
