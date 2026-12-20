import Foundation

enum MigrationSourceKind: String, Codable, CaseIterable, Sendable {
    case tinycast
    case pipcast
    case raycast
    case alfred
    case backup

    var displayName: String {
        switch self {
        case .tinycast: return "Tinycast"
        case .pipcast: return "Pipcast"
        case .raycast: return "Raycast"
        case .alfred: return "Alfred"
        case .backup: return "Backup"
        }
    }
}

struct MigrationSource: Identifiable, Hashable, Sendable {
    let kind: MigrationSourceKind
    let label: String
    let url: URL
    /// Settings and preferences files belonging to this source; a backup archive is the one file.
    var files: [URL] = []
    /// Support folders, extension roots, script folders or an Alfred package.
    var directories: [URL] = []
    /// A Raycast export cannot be read before the flow has its passphrase.
    var needsPassphrase = false

    var id: String { "\(kind.rawValue)|\(url.path)" }
}

/// A choice the old app's user made that grants a capability in Larchcast. Nothing here is
/// adopted until the migration's single confirmation says yes.
enum MigrationCapability: String, Codable, CaseIterable, Sendable, Hashable {
    case snippets
    case extensions
    case calendar
    case cameraPreview
    case quickActions
    case customCommands
    case dictation
    case autoJoinMeetings

    var title: String {
        switch self {
        case .snippets: return String(localized: "Snippets")
        case .extensions: return String(localized: "Extensions")
        case .calendar: return String(localized: "Calendar")
        case .cameraPreview: return String(localized: "Camera Preview")
        case .quickActions: return String(localized: "Quick Actions")
        case .customCommands: return String(localized: "Custom Commands")
        case .dictation: return String(localized: "Dictation")
        case .autoJoinMeetings: return String(localized: "Auto-join Meetings")
        }
    }
}

struct MigrationNote: Sendable, Hashable {
    var title: String
    var body: String
}

struct MigrationLearning: Sendable, Equatable {
    var ranking: [String: LauncherVisit]?
    var emoji: [FrequentEmoji]?
    var calculator: [CalcHistoryEntry]?
}

struct MigrationExtension: Sendable, Hashable {
    var installed: InstalledExtension
    /// Tinycast and Pipcast keep extension data beside the support root; Raycast copies code only.
    var supportRoot: URL?
}

struct MigrationCustomFolders: Sendable, Equatable {
    var snippetsFolder: String?
    var notesFolder: String?
}

struct MigrationQuicklink: Sendable, Hashable {
    var quicklink: Quicklink
    var alias: String?
}

/// Everything one source reader found, before any of it reaches Larchcast.
struct MigrationPayload: Sendable {
    var settings: SettingsBackup.SettingsData?
    var hotkeys: SettingsBackup.HotkeyBackup?
    var customCommands: [CustomCommand]?
    var quicklinks: [MigrationQuicklink]?
    var favoriteApps: [String]?
    var hiddenLauncherItems: [String]?
    var hiddenLauncherKinds: [String]?
    var launcherAliases: [String: String]?
    var pinnedEmoji: [String]?
    var snippets: [Snippet]?
    var notes: [MigrationNote]?
    var clipboard: [ClipboardItem]?
    var learning: MigrationLearning?
    var extensions: [MigrationExtension]?
    var capabilitySwitches: Set<MigrationCapability> = []
    var customFolders: MigrationCustomFolders?
    var skipped: [String] = []
    var conflicts: [String] = []
    var keychainItems: [String] = []
}

struct MigrationCounts: Codable, Sendable, Equatable {
    var settings = 0
    var hotkeys = 0
    var favorites = 0
    var aliases = 0
    var searchScopes = 0
    var snippets = 0
    var notes = 0
    var clipboard = 0
    var quicklinks = 0
    var customCommands = 0
    var extensions = 0
    var extensionData = 0
    var learning = 0
    var hiddenItems = 0
    var pinnedEmoji = 0

    var isEmpty: Bool { self == MigrationCounts() }
}

/// The merged, still-unapplied result of reading every discovered source.
struct MigrationPlan: Sendable {
    var sources: [MigrationSource]
    var payload: MigrationPayload
    var conflicts: [String]
    var skipped: [String]
    var keychainItems: [String]
    var workspace: URL

    var danger: MigrationDanger {
        MigrationDanger(
            executableCommands: payload.customCommands?.count ?? 0,
            extensionInstalls: payload.extensions?.count ?? 0,
            capabilitySwitches: payload.capabilitySwitches)
    }
}

struct MigrationDanger: Sendable, Equatable {
    var executableCommands = 0
    var extensionInstalls = 0
    var capabilitySwitches: Set<MigrationCapability> = []

    var isEmpty: Bool {
        executableCommands == 0 && extensionInstalls == 0 && capabilitySwitches.isEmpty
    }
}

/// Persisted after a completed run; Settings and onboarding read whether the one automatic run
/// already happened.
struct MigrationMarker: Codable, Sendable, Equatable {
    static let currentVersion = 1

    var version = Self.currentVersion
    var completedAt: Date
    var sources: [String]
    var counts: MigrationCounts
    var conflicts: [String]
    var skipped: [String]
    var keychainItems: [String]
    var redialGrants: [String]

    var result: MigrationResult {
        MigrationResult(
            completedAt: completedAt, sources: sources, counts: counts, conflicts: conflicts,
            skipped: skipped, keychainItems: keychainItems, redialGrants: redialGrants)
    }
}

struct MigrationResult: Sendable, Equatable {
    var completedAt: Date
    var sources: [String]
    var counts: MigrationCounts
    var conflicts: [String]
    var skipped: [String]
    var keychainItems: [String]
    var redialGrants: [String]

    var marker: MigrationMarker {
        MigrationMarker(
            completedAt: completedAt, sources: sources, counts: counts, conflicts: conflicts,
            skipped: skipped, keychainItems: keychainItems, redialGrants: redialGrants)
    }
}

enum MigrationError: LocalizedError, Equatable {
    case missingPassphrase(URL)
    case corruptSource(String)

    var errorDescription: String? {
        switch self {
        case .missingPassphrase:
            return String(localized: "This Raycast export needs its passphrase.")
        case .corruptSource(let name):
            return String(localized: "Couldn't read data from \(name).")
        }
    }
}

enum MigrationGrants {
    /// Bundle-owned capabilities can only be granted to Larchcast itself.
    static let redial = [
        "Accessibility", "Input Monitoring", "Screen Recording", "Microphone", "Camera",
        "Contacts", "Calendars", "Reminders", "Automation",
    ]
}

enum MigrationKeychainHints {
    static let all = [
        String(localized: "AI provider keys"),
        String(localized: "Custom AI headers"),
        String(localized: "MCP secrets"),
        String(localized: "Installed AI environment"),
    ]

    /// The old app's configuration says which kinds of secret it held, without reading Keychain.
    static func hints(settingsJSON data: Data?) -> [String] {
        guard let data,
            let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return [] }
        let ai = object["ai"] as? [String: Any]
        let mcp = object["mcp"] as? [String: Any]
        var hints: [String] = []
        if ai != nil { hints.append(all[0]); hints.append(all[1]) }
        if mcp != nil { hints.append(all[2]) }
        if (ai?["installed"] as? [String: Any])?.isEmpty == false { hints.append(all[3]) }
        return hints
    }
}

extension MigrationPayload {
    /// What the ready screen shows before anything is copied into Larchcast.
    var previewCounts: MigrationCounts {
        var counts = MigrationCounts()
        if let settings {
            counts.settings = nonNilFieldCount(settings)
            if let scopes = settings.searchScopes { counts.searchScopes = scopes.count }
        }
        if let customFolders {
            counts.settings += [customFolders.snippetsFolder, customFolders.notesFolder]
                .compactMap { $0 }.count
        }
        if let hotkeys {
            counts.hotkeys = hotkeyCount(hotkeys)
        }
        counts.favorites = favoriteApps?.count ?? 0
        counts.aliases = launcherAliases?.count ?? 0
        counts.snippets = snippets?.count ?? 0
        counts.notes = notes?.count ?? 0
        counts.clipboard = clipboard?.count ?? 0
        counts.quicklinks = quicklinks?.count ?? 0
        counts.customCommands = customCommands?.count ?? 0
        counts.extensions = extensions?.count ?? 0
        counts.extensionData = extensions?.filter { $0.supportRoot != nil }.count ?? 0
        if let learning {
            counts.learning = (learning.ranking?.count ?? 0) + (learning.emoji?.count ?? 0)
                + (learning.calculator?.count ?? 0)
        }
        counts.hiddenItems = (hiddenLauncherItems?.count ?? 0) + (hiddenLauncherKinds?.count ?? 0)
        counts.pinnedEmoji = pinnedEmoji?.count ?? 0
        return counts
    }

    private func nonNilFieldCount(_ value: Any) -> Int {
        Mirror(reflecting: value).children.filter { child in
            let mirror = Mirror(reflecting: child.value)
            return !(mirror.displayStyle == .optional && mirror.children.isEmpty)
        }.count
    }

    private func hotkeyCount(_ hotkeys: SettingsBackup.HotkeyBackup) -> Int {
        var total = (hotkeys.togglePalette == nil ? 0 : 1) + (hotkeys.dictation == nil ? 0 : 1)
        let maps: [[String: HotKeyBinding]?] = [
            hotkeys.commands, hotkeys.apps, hotkeys.panes, hotkeys.customCommands,
            hotkeys.systemActions, hotkeys.windowCommands, hotkeys.quicklinks,
            hotkeys.quickActions, hotkeys.appleShortcuts, hotkeys.snippets,
            hotkeys.extensionCommands, hotkeys.windowLayouts, hotkeys.windowRooms,
            hotkeys.customWindowSizes,
        ]
        total += maps.reduce(0) { $0 + ($1?.count ?? 0) }
        return total
    }
}
