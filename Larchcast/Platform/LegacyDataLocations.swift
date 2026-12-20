// Modified for the Larchcast fork on 2026-12-20.
// Larchcast modifications Copyright (C) 2026 Alexander Willner.
// Based on Tinycast, Copyright (C) 2026 Abue Ammar, AGPL-3.0-or-later.
import Foundation

/// Earlier launchers' data roots, kept readable so first-launch migration can copy from them.
/// Nothing here is modified or deleted: originals stay in place.
enum LegacyDataLocations {
    static let tinycastBundleIDs = [
        "com.abueammar.tinycast", "com.abueammar.tinycast.beta", "com.abueammar.tinycast.dev",
    ]
    static let modernTinycastBundleIDs = [
        "com.tinycast.app", "com.tinycast.app.beta", "com.tinycast.app.dev",
    ]
    static let tinycastConfigFolders = ["tinycast", "tinycast-dev", "tinycast-beta"]
    static let pipcastBundleIDs = [
        "io.github.msarheed.pipcast.app", "io.github.msarheed.pipcast.app.beta",
        "io.github.msarheed.pipcast.app.dev",
    ]
    static let pipcastConfigFolders = ["pipcast", "pipcast-dev", "pipcast-beta"]

    static let raycastConfigDirectory = ".config/raycast"
    static let raycastExtensionsDirectory = ".config/raycast/extensions"
    static let raycastScriptCommandsDirectory = ".config/raycast/script-commands"
    static let raycastExportExtension = "rayconfig"
    static let alfredPreferencesPath = "Library/Application Support/Alfred/Alfred.alfredpreferences"
    static let pipcastConfigDirectory = ".config/pipcast"
    static let pipcastSettingsPath = ".config/pipcast/settings.json"
    static let legacyBackupExtensions = ["tinycast", "raycast", "pipcast", "larchcast"]
    static let migrationSearchFolders = ["Downloads", "Desktop", "Documents"]

    static func home(_ relativePath: String, home: URL = FileManager.default.homeDirectoryForCurrentUser)
        -> URL
    {
        home.appending(path: relativePath)
    }

    static func tinycastSettingsFiles(
        home: URL = FileManager.default.homeDirectoryForCurrentUser
    ) -> [URL] {
        tinycastConfigFolders.map {
            home.appending(path: ".config/\($0)/settings.json")
        }
    }

    static func tinycastSupportDirectories(
        home: URL = FileManager.default.homeDirectoryForCurrentUser
    ) -> [URL] {
        tinycastBundleIDs.map {
            home.appending(path: "Library/Application Support/\($0)")
        }
    }

    static func pipcastSettingsFiles(
        home: URL = FileManager.default.homeDirectoryForCurrentUser
    ) -> [URL] {
        pipcastConfigFolders.map {
            home.appending(path: ".config/\($0)/settings.json")
        }
    }

    static func tinycastSupportDirectoriesAll(
        home: URL = FileManager.default.homeDirectoryForCurrentUser
    ) -> [URL] {
        (tinycastBundleIDs + modernTinycastBundleIDs).map {
            home.appending(path: "Library/Application Support/\($0)")
        }
    }

    static func pipcastSupportDirectories(
        home: URL = FileManager.default.homeDirectoryForCurrentUser
    ) -> [URL] {
        pipcastBundleIDs.map {
            home.appending(path: "Library/Application Support/\($0)")
        }
    }

    static func preferencesPlist(
        bundleID: String, home: URL = FileManager.default.homeDirectoryForCurrentUser
    ) -> URL {
        home.appending(path: "Library/Preferences/\(bundleID).plist")
    }

    static func raycastScriptCommands(
        home: URL = FileManager.default.homeDirectoryForCurrentUser
    ) -> URL {
        home.appending(path: raycastScriptCommandsDirectory)
    }

    static func raycastExtensions(
        home: URL = FileManager.default.homeDirectoryForCurrentUser
    ) -> URL {
        home.appending(path: raycastExtensionsDirectory)
    }

    static func alfredPreferences(
        home: URL = FileManager.default.homeDirectoryForCurrentUser
    ) -> URL {
        home.appending(path: alfredPreferencesPath)
    }

    static func pipcastSettings(
        home: URL = FileManager.default.homeDirectoryForCurrentUser
    ) -> URL {
        home.appending(path: pipcastSettingsPath)
    }
}
