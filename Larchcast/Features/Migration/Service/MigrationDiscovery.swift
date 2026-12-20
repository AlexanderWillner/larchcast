import Foundation

/// Finds every supported legacy source under a home directory. Nothing here creates or writes.
enum MigrationDiscovery {
    static func discover(
        home: URL = FileManager.default.homeDirectoryForCurrentUser,
        fileManager: FileManager = .default
    ) -> [MigrationSource] {
        var sources: [MigrationSource] = []
        var tinycastBackup: URL?

        if let tinycast = tinycastSource(home: home, fileManager: fileManager, backup: &tinycastBackup) {
            sources.append(tinycast)
        }
        if let raycast = raycastSource(home: home, fileManager: fileManager) {
            sources.append(raycast)
        }
        if let alfred = alfredSource(home: home, fileManager: fileManager) {
            sources.append(alfred)
        }
        if let pipcast = pipcastSource(home: home, fileManager: fileManager) {
            sources.append(pipcast)
        }
        if let backup = backupSource(home: home, excluding: tinycastBackup, fileManager: fileManager) {
            sources.append(backup)
        }
        return sources
    }

    // MARK: - Tinycast

    private static func tinycastSource(
        home: URL, fileManager: FileManager, backup: inout URL?
    ) -> MigrationSource? {
        let settingsFiles = LegacyDataLocations.tinycastSettingsFiles(home: home)
            .filter { fileManager.fileExists(atPath: $0.path) }
        let support = LegacyDataLocations.tinycastSupportDirectoriesAll(home: home)
            .filter { fileManager.fileExists(atPath: $0.path) }
        let preferences = (
            LegacyDataLocations.tinycastBundleIDs + LegacyDataLocations.modernTinycastBundleIDs
        ).map { LegacyDataLocations.preferencesPlist(bundleID: $0, home: home) }
            .filter { fileManager.fileExists(atPath: $0.path) }
        if !settingsFiles.isEmpty || !support.isEmpty || !preferences.isEmpty {
            let primary = settingsFiles.first ?? support.first ?? preferences.first!
            let files = settingsFiles + preferences
            return MigrationSource(
                kind: .tinycast, label: "Tinycast", url: primary, files: files,
                directories: support)
        }
        guard let archive = newestBackup(extensions: ["tinycast"], home: home, fileManager: fileManager)
        else { return nil }
        backup = archive
        return MigrationSource(
            kind: .tinycast, label: "Tinycast backup", url: archive, files: [archive])
    }

    // MARK: - Pipcast

    private static func pipcastSource(home: URL, fileManager: FileManager) -> MigrationSource? {
        let settingsFiles = LegacyDataLocations.pipcastSettingsFiles(home: home)
            .filter { fileManager.fileExists(atPath: $0.path) }
        let support = LegacyDataLocations.pipcastSupportDirectories(home: home)
            .filter { fileManager.fileExists(atPath: $0.path) }
        let preferences = LegacyDataLocations.pipcastBundleIDs.map {
            LegacyDataLocations.preferencesPlist(bundleID: $0, home: home)
        }.filter { fileManager.fileExists(atPath: $0.path) }
        guard !settingsFiles.isEmpty || !support.isEmpty || !preferences.isEmpty else { return nil }
        let primary = settingsFiles.first ?? support.first ?? preferences.first!
        return MigrationSource(
            kind: .pipcast, label: "Pipcast", url: primary, files: settingsFiles + preferences,
            directories: support)
    }

    // MARK: - Raycast

    private static func raycastSource(home: URL, fileManager: FileManager) -> MigrationSource? {
        let roots = [
            LegacyDataLocations.raycastExtensions(home: home),
            home.appending(path: ".config/raycast-x/extensions"),
        ].filter { hasEntries($0, fileManager: fileManager) }
        let scriptDirectory = LegacyDataLocations.raycastScriptCommands(home: home)
        let scripts =
            fileManager.fileExists(atPath: scriptDirectory.path) && isDirectory(scriptDirectory)
            ? [scriptDirectory] : []
        let export = newestRaycastExport(home: home, fileManager: fileManager)
        guard !roots.isEmpty || !scripts.isEmpty || export != nil else { return nil }
        let primary = export ?? roots.first ?? scripts.first!
        return MigrationSource(
            kind: .raycast, label: "Raycast", url: primary,
            files: export.map { [$0] } ?? [],
            directories: roots + scripts,
            needsPassphrase: export != nil)
    }

    private static func newestRaycastExport(home: URL, fileManager: FileManager) -> URL? {
        candidates(extension: LegacyDataLocations.raycastExportExtension, home: home, fileManager: fileManager)
            .sorted { modified($0) > modified($1) }
            .first { url in
                guard let handle = try? FileHandle(forReadingFrom: url) else { return false }
                defer { try? handle.close() }
                guard let head = try? handle.read(upToCount: 8) else { return false }
                return RaycastDecoder.isExport(head)
            }
    }

    // MARK: - Alfred

    private static func alfredSource(home: URL, fileManager: FileManager) -> MigrationSource? {
        let standard = LegacyDataLocations.alfredPreferences(home: home)
        var package: URL?
        if AlfredPreferencesReader.isPackage(standard, fileManager: fileManager) {
            package = standard
        } else if let synced = alfredSyncFolder(home: home, fileManager: fileManager) {
            let candidate =
                synced.lastPathComponent.hasSuffix(".alfredpreferences")
                ? synced : synced.appendingPathComponent("Alfred.alfredpreferences")
            if AlfredPreferencesReader.isPackage(candidate, fileManager: fileManager) {
                package = candidate
            }
        }
        guard let package else { return nil }
        return MigrationSource(
            kind: .alfred, label: "Alfred", url: package, directories: [package])
    }

    /// Alfred's sync folder is named in its preferences plist; the package may live at the folder
    /// root or one level down.
    private static func alfredSyncFolder(home: URL, fileManager: FileManager) -> URL? {
        let plists = [
            home.appending(path: "Library/Application Support/Alfred/prefs.plist"),
            home.appending(path: "Library/Preferences/com.runningwithcrayons.Alfred-Preferences.plist"),
        ]
        for plistURL in plists {
            guard let data = try? Data(contentsOf: plistURL),
                let plist = try? PropertyListSerialization.propertyList(from: data, format: nil)
                    as? [String: Any]
            else { continue }
            let keys = ["syncfolder", "syncFolder", "syncFolderPath", "sync_folder"]
            guard
                let raw = keys.compactMap({ plist[$0] as? String }).first(where: { !$0.isEmpty })
            else { continue }
            let url = URL(
                fileURLWithPath: (raw as NSString).expandingTildeInPath, isDirectory: true)
                .standardizedFileURL
            if fileManager.fileExists(atPath: url.path) { return url }
            // Alfred's own `current` may name the package directly.
        }
        if let raw = alfredPreferenceString(key: "syncfolder", home: home),
            fileManager.fileExists(atPath: (raw as NSString).expandingTildeInPath)
        {
            return URL(
                fileURLWithPath: (raw as NSString).expandingTildeInPath, isDirectory: true)
        }
        return nil
    }

    private static func alfredPreferenceString(key: String, home: URL) -> String? {
        let plistURL = home.appending(
            path: "Library/Preferences/com.runningwithcrayons.Alfred-Preferences.plist")
        guard let data = try? Data(contentsOf: plistURL),
            let plist = try? PropertyListSerialization.propertyList(from: data, format: nil)
                as? [String: Any]
        else { return nil }
        return plist[key] as? String
    }

    // MARK: - Backups

    private static func backupSource(
        home: URL, excluding tinycastBackup: URL?, fileManager: FileManager
    ) -> MigrationSource? {
        let extensions = LegacyDataLocations.legacyBackupExtensions.filter { $0 != "tinycast" }
        let candidates = candidates(extension: nil, home: home, fileManager: fileManager).filter {
            let ext = $0.pathExtension.lowercased()
            return extensions.contains(ext)
                || (ext == "tinycast" && $0 != tinycastBackup)
        }
        guard let newest = candidates.max(by: { lhs, rhs in
            let left = modified(lhs)
            let right = modified(rhs)
            return left != right ? left < right : lhs.lastPathComponent > rhs.lastPathComponent
        }) else { return nil }
        return MigrationSource(
            kind: .backup, label: newest.lastPathComponent, url: newest, files: [newest])
    }

    // MARK: - Helpers

    private static func candidates(
        extension ext: String?, home: URL, fileManager: FileManager
    ) -> [URL] {
        LegacyDataLocations.migrationSearchFolders.flatMap { folder -> [URL] in
            let directory = home.appending(path: folder, directoryHint: .isDirectory)
            let entries =
                (try? fileManager.contentsOfDirectory(
                    at: directory, includingPropertiesForKeys: [.isRegularFileKey],
                    options: [.skipsHiddenFiles])) ?? []
            return entries.filter { url in
                guard (try? url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true
                else { return false }
                guard let ext else { return true }
                return url.pathExtension.lowercased() == ext
            }
        }
    }

    private static func newestBackup(
        extensions: Set<String>, home: URL, fileManager: FileManager
    ) -> URL? {
        candidates(extension: nil, home: home, fileManager: fileManager)
            .filter { extensions.contains($0.pathExtension.lowercased()) }
            .max { modified($0) < modified($1) }
    }

    private static func modified(_ url: URL) -> Date {
        (try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate)
            ?? .distantPast
    }

    private static func hasEntries(_ directory: URL, fileManager: FileManager) -> Bool {
        let entries = try? fileManager.contentsOfDirectory(
            at: directory, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])
        return !(entries ?? []).isEmpty
    }

    private static func isDirectory(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true
    }
}
