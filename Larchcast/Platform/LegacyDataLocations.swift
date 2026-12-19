// Modified for the Larchcast fork on 2026-12-19.
// Larchcast modifications Copyright (C) 2026 Alexander Willner.
// Based on Tinycast, Copyright (C) 2026 Abue Ammar, AGPL-3.0-or-later.
import Foundation

/// Earlier launchers' data roots, kept readable so planned first-launch migration can copy from them.
/// Nothing here is modified or deleted: originals stay in place.
enum LegacyDataLocations {
    static let tinycastBundleIDs = [
        "com.abueammar.tinycast", "com.abueammar.tinycast.beta", "com.abueammar.tinycast.dev",
    ]
    static let tinycastConfigFolders = ["tinycast", "tinycast-dev", "tinycast-beta"]

    static let raycastConfigDirectory = ".config/raycast"
    static let raycastExtensionsDirectory = ".config/raycast/extensions"
    static let raycastExportExtension = "rayconfig"
    static let alfredPreferencesPath = "Library/Application Support/Alfred/Alfred.alfredpreferences"
    static let pipcastConfigDirectory = ".config/pipcast"
    static let pipcastSettingsPath = ".config/pipcast/settings.json"
    static let legacyBackupExtensions = ["tinycast", "raycast", "pipcast"]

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
