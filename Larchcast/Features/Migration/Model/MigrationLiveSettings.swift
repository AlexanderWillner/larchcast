import Foundation

/// Reads a Tinycast or Pipcast `settings.json` without touching the file. Live settings carry the
/// same keys as Larchcast's settings file, so the file parser's typed keys are the schema.
enum MigrationLiveSettings {
    struct Result: Sendable {
        var settings: SettingsBackup.SettingsData?
        var hotkeys: SettingsBackup.HotkeyBackup?
        var launcherAliases: [String: String]?
        var hiddenItems: [String]?
        var snippetsFolder: String?
        var notesFolder: String?
        var skipped: [String] = []
    }

    static func read(_ data: Data, spelling: HotKeySpelling?) throws -> Result {
        let parsed: SettingsFileFormat.Parsed
        do {
            parsed = try SettingsFileFormat.parse(data)
        } catch {
            throw MigrationError.corruptSource("settings.json")
        }
        let values = parsed.values
        var result = Result()
        var settings = SettingsBackup.SettingsData()
        var mapped = false
        var hotkeys = SettingsBackup.HotkeyBackup()
        var aliases: [String: String] = [:]
        var hidden: [String] = []

        func bool(_ key: SettingsFileKey) -> Bool? { values[key]?.bool }
        func int(_ key: SettingsFileKey) -> Int? { values[key]?.int }
        func string(_ key: SettingsFileKey) -> String? { values[key]?.string }
        func strings(_ key: SettingsFileKey) -> [String]? { values[key].flatMap([String].init(settingsJSON:)) }
        func rawString<T: SettingsFileRawValue>(_ key: SettingsFileKey, _ type: T.Type) -> String?
        where T.RawValue == String {
            values[key].flatMap { T(settingsJSON: $0)?.rawValue }
        }
        func rawInt<T: SettingsFileRawValue>(_ key: SettingsFileKey, _ type: T.Type) -> Int?
        where T.RawValue == Int {
            values[key].flatMap { T(settingsJSON: $0)?.rawValue }
        }
        func token<T: SettingsFileToken & RawRepresentable>(_ key: SettingsFileKey, _ type: T.Type) -> Int?
        where T.RawValue == Int {
            values[key].flatMap { T(settingsJSON: $0)?.rawValue }
        }
        func setField<Value>(_ value: Value?, _ assign: (inout SettingsBackup.SettingsData, Value) -> Void) {
            guard let value else { return }
            assign(&settings, value)
            mapped = true
        }

        setField(bool(.clipboardEnabled)) { $0.clipboardEnabled = $1 }
        setField(token(.clipboardRetention, ClipboardRetention.self)) { $0.clipboardRetentionDays = $1 }
        setField(rawString(.clipboardDefaultAction, ClipboardDefaultAction.self)) {
            $0.clipboardDefaultAction = $1
        }
        setField(strings(.clipboardDisabledApps)) { $0.clipboardDisabledApps = $1 }
        setField(rawString(.hyperKey, HyperKeyPhysicalKey.self)) { $0.hyperKey = $1 }
        setField(bool(.hyperKeyIncludesShift)) { $0.hyperKeyIncludesShift = $1 }
        setField(rawString(.hyperKeyQuickPress, HyperKeyQuickPress.self)) { $0.hyperKeyQuickPress = $1 }
        setField(bool(.hyperKeySecureInputCompatibility)) { $0.hyperKeySecureInputCompatibility = $1 }
        setField(bool(.emojiEnabled)) { $0.emojiEnabled = $1 }
        setField(rawString(.emojiSkinTone, EmojiSkinTone.self)) { $0.emojiSkinTone = $1 }
        setField(rawInt(.emojiGridColumns, EmojiGridColumns.self)) { $0.emojiGridColumns = $1 }
        setField(bool(.showInMenuBar)) { $0.showInMenuBar = $1 }
        setField(bool(.automaticallyCheckForUpdates)) { $0.automaticallyCheckForUpdates = $1 }
        setField(rawInt(.popToRootTimeout, PopToRootTimeout.self)) { $0.popToRootSeconds = $1 }
        setField(rawString(.escapeKeyBehavior, EscapeKeyBehavior.self)) { $0.escapeKeyBehavior = $1 }
        setField(rawString(.appearance, AppAppearance.self)) { $0.appearance = $1 }
        setField(rawString(.language, AppLanguage.self)) { $0.language = $1 }
        setField(rawString(.calcNumberStyle, CalcNumberStyle.self)) { $0.calcNumberStyle = $1 }
        setField(rawString(.interfaceSize, InterfaceSize.self)) { $0.interfaceSize = $1 }
        setField(bool(.compactMode)) { $0.compactMode = $1 }
        if let json = values[.widgetLayout], let layout = WidgetLayout(settingsJSON: json) {
            settings.widgetLayout = layout
            mapped = true
        }
        setField(strings(.compactBarCommands)) { $0.compactBarCommands = $1 }
        setField(strings(.searchScopes)) { $0.searchScopes = $1 }
        setField(bool(.launcherShowsSuggestions)) { $0.launcherShowsSuggestions = $1 }
        setField(rawString(.rootSearchSensitivity, SearchSensitivity.self)) { $0.rootSearchSensitivity = $1 }
        setField(bool(.openOnCursorScreen)) { $0.openOnCursorScreen = $1 }
        setField(bool(.paletteDraggable)) { $0.paletteDraggable = $1 }
        setField(bool(.animationsEnabled)) { $0.animationsEnabled = $1 }
        setField(rawString(.iconStyle, IconStyle.self)) { $0.iconStyle = $1 }
        setField(bool(.fileSearchEnabled)) { $0.fileSearchEnabled = $1 }
        setField(strings(.fileSearchScopes)) { $0.fileSearchScopes = $1 }
        setField(strings(.fileSearchIgnorePatterns)) { $0.fileSearchIgnorePatterns = $1 }
        setField(strings(.fileSearchRemovedDefaultPatterns)) { $0.fileSearchRemovedDefaultPatterns = $1 }
        setField(bool(.fileSearchShowInLauncher)) { $0.fileSearchShowInLauncher = $1 }
        setField(bool(.fileSearchIncludesHiddenFiles)) { $0.fileSearchIncludesHiddenFiles = $1 }
        setField(bool(.notesEnabled)) { $0.notesEnabled = $1 }
        setField(bool(.notesRendersMarkdown)) { $0.notesRendersMarkdown = $1 }
        setField(bool(.notesShowsFormattingBar)) { $0.notesShowsFormattingBar = $1 }
        setField(bool(.notesShowsInMenuBar)) { $0.notesShowsInMenuBar = $1 }
        setField(bool(.customCommandsEnabled)) { $0.customCommandsEnabled = $1 }
        setField(bool(.customCommandsShowInLauncher)) { $0.customCommandsShowInLauncher = $1 }
        setField(bool(.snippetsShowInLauncher)) { $0.snippetsShowInLauncher = $1 }
        setField(rawString(.snippetDefaultAction, SnippetDefaultAction.self)) { $0.snippetDefaultAction = $1 }
        setField(bool(.navigationEnabled)) { $0.navigationEnabled = $1 }
        setField(strings(.menuSearchDisabledApps)) { $0.menuSearchDisabledApps = $1 }
        setField(bool(.menuSearchShowsAppleMenu)) { $0.menuSearchShowsAppleMenu = $1 }
        setField(bool(.windowManagementEnabled)) { $0.windowManagementEnabled = $1 }
        setField(bool(.windowManagementShowInLauncher)) { $0.windowManagementShowInLauncher = $1 }
        setField(int(.windowGap)) { $0.windowGap = $1 }
        setField(rawString(.windowCycle, WindowCycle.self)) { $0.windowCycle = $1 }
        setField(bool(.windowWrapsDisplays)) { $0.windowWrapsDisplays = $1 }
        setField(bool(.windowKeepsProportions)) { $0.windowKeepsProportions = $1 }
        setField(bool(.windowLayoutsShowInLauncher)) { $0.windowLayoutsShowInLauncher = $1 }
        setField(bool(.windowRoomsShowInLauncher)) { $0.windowRoomsShowInLauncher = $1 }
        setField(bool(.quicklinksEnabled)) { $0.quicklinksEnabled = $1 }
        setField(bool(.quicklinksShowInLauncher)) { $0.quicklinksShowInLauncher = $1 }
        setField(bool(.quicklinkOpensNewWindow)) { $0.quicklinkOpensNewWindow = $1 }
        setField(bool(.quicklinkPassesSelectedText)) { $0.quicklinkPassesSelectedText = $1 }
        setField(bool(.quicklinkConfirmsBeforeDelete)) { $0.quicklinkConfirmsBeforeDelete = $1 }
        setField(bool(.appleShortcutsEnabled)) { $0.appleShortcutsEnabled = $1 }
        setField(bool(.extensionsShowInLauncher)) { $0.extensionsShowInLauncher = $1 }
        setField(bool(.calendarShowInLauncher)) { $0.calendarShowInLauncher = $1 }
        setField(token(.calendarLauncherLimit, CalendarLauncherLimit.self)) { $0.calendarLauncherLimit = $1 }
        setField(token(.calendarSpan, MeetingSpan.self)) { $0.calendarSpan = $1 }
        setField(rawInt(.joinWindowMinutes, JoinWindow.self)) { $0.joinWindowMinutes = $1 }
        setField(bool(.autoJoinConfirms)) { $0.autoJoinConfirms = $1 }
        setField(bool(.autoJoinNamedProvidersOnly)) { $0.autoJoinNamedProvidersOnly = $1 }
        setField(token(.menuBarEvents, MenuBarEvents.self)) { $0.menuBarEvents = $1 }
        setField(token(.calendarMenuBarDisplay, CalendarMenuBarDisplay.self)) {
            $0.calendarMenuBarDisplay = $1
        }
        setField(bool(.menuBarLinkedEventsOnly)) { $0.menuBarLinkedEventsOnly = $1 }
        setField(bool(.calendarMenuBarHidesWhenEmpty)) { $0.calendarMenuBarHidesWhenEmpty = $1 }
        setField(token(.hideCurrentEvent, HideCurrentEvent.self)) { $0.hideCurrentEvent = $1 }
        setField(bool(.supportReminders)) { $0.supportReminders = $1 }

        if let folder = string(.snippetsFolder), AppPaths.isFolderPath(folder) {
            result.snippetsFolder = folder
        }
        if let folder = string(.notesFolder), AppPaths.isFolderPath(folder) {
            result.notesFolder = folder
        }

        if let spelling {
            if let text = string(.launcherShortcut), let binding = spelling.binding(from: text) {
                hotkeys.togglePalette = binding
            }
            if let text = string(.dictationShortcut), let binding = spelling.binding(from: text) {
                hotkeys.dictation = binding
            }
        }

        // Launcher records carry each app, pane, system action and command's shortcut, alias and visibility.
        if let json = values[.applications], let decoded = records(json) {
            for (bundleID, record) in decoded.records {
                if let shortcut = record.shortcut, let binding = spelling?.binding(from: shortcut) {
                    var map = hotkeys.apps ?? [:]
                    map[bundleID] = binding
                    hotkeys.apps = map
                }
                if let alias = cleaned(record.alias) { aliases[bundleID] = alias }
                if !record.showInLauncher { hidden.append(bundleID) }
            }
            result.skipped.append(contentsOf: decoded.problems)
        }
        if let json = values[.systemSettings], let decoded = records(json) {
            for (bundleID, record) in decoded.records {
                if let shortcut = record.shortcut, let binding = spelling?.binding(from: shortcut) {
                    var map = hotkeys.panes ?? [:]
                    map[bundleID] = binding
                    hotkeys.panes = map
                }
                if let alias = cleaned(record.alias) { aliases[bundleID] = alias }
                if !record.showInLauncher { hidden.append(bundleID) }
            }
            result.skipped.append(contentsOf: decoded.problems)
        }
        let actions = Dictionary(
            uniqueKeysWithValues: SystemActionCatalog.all.map { ($0.id.rawValue, $0) })
        if let json = values[.systemActions], let decoded = records(json) {
            for (name, record) in decoded.records {
                guard let action = actions[name] else { continue }
                if let shortcut = record.shortcut, let binding = spelling?.binding(from: shortcut) {
                    var map = hotkeys.systemActions ?? [:]
                    map[action.id.rawValue] = binding
                    hotkeys.systemActions = map
                }
                if let alias = cleaned(record.alias) { aliases[action.entryID] = alias }
                if !record.showInLauncher { hidden.append(action.entryID) }
            }
            result.skipped.append(contentsOf: decoded.problems)
        }
        let commandsByName = Dictionary(
            CommandID.allCases.map { command -> (String, CommandID) in
                let raw = command.rawValue
                let name = raw.firstIndex(of: ":").map { String(raw[raw.index(after: $0)...]) } ?? raw
                return (name, command)
            }, uniquingKeysWith: { first, _ in first })
        let commandKeys: [SettingsFileKey] = [
            .builtInCommands, .fileSearchCommands, .notesCommands, .snippetsCommands,
            .navigationCommands, .windowManagementCommands, .clipboardCommands, .emojiCommands,
            .calendarCommands, .quicklinkCommands, .quickActionCommands, .aiCommands,
        ]
        for key in commandKeys {
            guard let json = values[key], let decoded = records(json) else { continue }
            for (name, record) in decoded.records {
                guard let command = commandsByName[name] else { continue }
                if let shortcut = record.shortcut, let binding = spelling?.binding(from: shortcut),
                    let action = command.hotKeyAction
                {
                    var map = hotkeys.commands ?? [:]
                    map[command.rawValue] = binding
                    hotkeys.commands = map
                    _ = action
                }
                if let alias = cleaned(record.alias) { aliases[command.rawValue] = alias }
                if !record.showInLauncher { hidden.append(command.rawValue) }
            }
            result.skipped.append(contentsOf: decoded.problems)
        }

        if mapped { result.settings = settings }
        if !aliases.isEmpty { result.launcherAliases = aliases }
        if !hidden.isEmpty { result.hiddenItems = hidden }
        if hotkeys.togglePalette != nil || hotkeys.dictation != nil || hotkeys.apps != nil
            || hotkeys.panes != nil || hotkeys.systemActions != nil || hotkeys.commands != nil
        {
            result.hotkeys = hotkeys
        }
        return result
    }

    private static func records(_ json: SettingsFileJSON) -> LauncherFileFormat.Decoded? {
        LauncherFileFormat.records(from: json) { _ in LauncherFileFormat.Record() }
    }

    private static func cleaned(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}

/// The legacy app's `UserDefaults` plist, read as a file only. It carries favorites, aliases,
/// visibility, capability switches and every hotkey, including custom commands and quicklinks.
enum MigrationPreferencesPlist {
    struct Result: Sendable {
        var favoriteApps: [String]?
        var launcherAliases: [String: String]?
        var hiddenItems: [String]?
        var hiddenKinds: [String]?
        var hotkeys: SettingsBackup.HotkeyBackup?
        var capabilities: Set<MigrationCapability> = []
    }

    static func read(_ data: Data) throws -> Result {
        guard let plist = try? PropertyListSerialization.propertyList(from: data, format: nil)
            as? [String: Any]
        else { throw MigrationError.corruptSource("preferences") }
        var result = Result()
        result.favoriteApps = plist["favoriteApps"] as? [String]
        result.launcherAliases = plist["launcherAliases"] as? [String: String]
        result.hiddenItems = plist["hiddenLauncherItems"] as? [String]
        result.hiddenKinds = plist["hiddenLauncherKinds"] as? [String]

        let switches: [(AppSettingsKey, MigrationCapability)] = [
            (.snippetsEnabled, .snippets), (.extensionsEnabled, .extensions),
            (.calendarEnabled, .calendar), (.cameraPreview, .cameraPreview),
            (.quickActionsEnabled, .quickActions), (.dictationEnabled, .dictation),
            (.autoJoinMeetings, .autoJoinMeetings),
        ]
        for (key, capability) in switches where plist[key.rawValue] as? Bool == true {
            result.capabilities.insert(capability)
        }

        var hotkeys = SettingsBackup.HotkeyBackup()
        for (key, value) in plist where key.hasPrefix("hotkey.") {
            guard let json = value as? String,
                let binding = try? JSONDecoder().decode(HotKeyBinding.self, from: Data(json.utf8))
            else { continue }
            let suffix = String(key.dropFirst("hotkey.".count))
            if suffix == "togglePalette" {
                hotkeys.togglePalette = binding
            } else if suffix == "dictation" {
                hotkeys.dictation = binding
            } else if suffix.hasPrefix("app.") {
                let id = String(suffix.dropFirst(4))
                var map = hotkeys.apps ?? [:]
                map[id] = binding
                hotkeys.apps = map
            } else if suffix.hasPrefix("pane.") {
                let id = String(suffix.dropFirst(5))
                var map = hotkeys.panes ?? [:]
                map[id] = binding
                hotkeys.panes = map
            } else if suffix.hasPrefix("customCommand.") {
                let id = String(suffix.dropFirst("customCommand.".count))
                var map = hotkeys.customCommands ?? [:]
                map[id.lowercased()] = binding
                hotkeys.customCommands = map
            } else if suffix.hasPrefix("systemAction.") {
                let id = String(suffix.dropFirst("systemAction.".count))
                var map = hotkeys.systemActions ?? [:]
                map[id] = binding
                hotkeys.systemActions = map
            } else if suffix.hasPrefix("windowCommand.") {
                let id = String(suffix.dropFirst("windowCommand.".count))
                var map = hotkeys.windowCommands ?? [:]
                map[id] = binding
                hotkeys.windowCommands = map
            } else if suffix.hasPrefix("quicklink.") {
                let id = String(suffix.dropFirst("quicklink.".count))
                var map = hotkeys.quicklinks ?? [:]
                map[id.lowercased()] = binding
                hotkeys.quicklinks = map
            } else if suffix.hasPrefix("quickAction.") {
                let id = String(suffix.dropFirst("quickAction.".count))
                var map = hotkeys.quickActions ?? [:]
                map[id.lowercased()] = binding
                hotkeys.quickActions = map
            } else if suffix.hasPrefix("appleShortcut.") {
                let id = String(suffix.dropFirst("appleShortcut.".count))
                var map = hotkeys.appleShortcuts ?? [:]
                map[id.lowercased()] = binding
                hotkeys.appleShortcuts = map
            } else if suffix.hasPrefix("syncAppleShortcut.") {
                let id = String(suffix.dropFirst("syncAppleShortcut.".count))
                var map = hotkeys.appleShortcuts ?? [:]
                map[id.lowercased()] = binding
                hotkeys.appleShortcuts = map
            } else if suffix.hasPrefix("snippet.") {
                let id = String(suffix.dropFirst("snippet.".count))
                var map = hotkeys.snippets ?? [:]
                map[URL(fileURLWithPath: id).lastPathComponent] = binding
                hotkeys.snippets = map
            } else if suffix.hasPrefix("extensionCommand.") {
                let id = String(suffix.dropFirst("extensionCommand.".count))
                var map = hotkeys.extensionCommands ?? [:]
                map[id] = binding
                hotkeys.extensionCommands = map
            } else if suffix.hasPrefix("windowLayout.") {
                let id = String(suffix.dropFirst("windowLayout.".count))
                var map = hotkeys.windowLayouts ?? [:]
                map[id.lowercased()] = binding
                hotkeys.windowLayouts = map
            } else if suffix.hasPrefix("windowRoom.") {
                let id = String(suffix.dropFirst("windowRoom.".count))
                var map = hotkeys.windowRooms ?? [:]
                map[id.lowercased()] = binding
                hotkeys.windowRooms = map
            } else if suffix.hasPrefix("customWindowSize.") {
                let id = String(suffix.dropFirst("customWindowSize.".count))
                var map = hotkeys.customWindowSizes ?? [:]
                map[id.lowercased()] = binding
                hotkeys.customWindowSizes = map
            } else if let command = CommandID(rawValue: suffix), command.hotKeyAction != nil {
                var map = hotkeys.commands ?? [:]
                map[command.rawValue] = binding
                hotkeys.commands = map
            }
        }
        if hotkeys.togglePalette != nil || hotkeys.dictation != nil || hotkeys.commands != nil
            || hotkeys.apps != nil || hotkeys.panes != nil || hotkeys.customCommands != nil
            || hotkeys.systemActions != nil || hotkeys.windowCommands != nil
            || hotkeys.quicklinks != nil || hotkeys.quickActions != nil
            || hotkeys.appleShortcuts != nil || hotkeys.snippets != nil
            || hotkeys.extensionCommands != nil || hotkeys.windowLayouts != nil
            || hotkeys.windowRooms != nil || hotkeys.customWindowSizes != nil
        {
            result.hotkeys = hotkeys
        }
        return result
    }

    /// Fills only entries the settings file did not already name, so one source never conflicts
    /// with itself.
    static func merging(
        _ base: SettingsBackup.HotkeyBackup?, _ extra: SettingsBackup.HotkeyBackup?
    ) -> SettingsBackup.HotkeyBackup? {
        guard var base else { return extra }
        guard let extra else { return base }
        if base.togglePalette == nil { base.togglePalette = extra.togglePalette }
        if base.dictation == nil { base.dictation = extra.dictation }
        func fill(_ current: inout [String: HotKeyBinding]?, _ incoming: [String: HotKeyBinding]?) {
            guard let incoming else { return }
            var map = current ?? [:]
            for (key, value) in incoming where map[key] == nil { map[key] = value }
            current = map.isEmpty ? nil : map
        }
        fill(&base.commands, extra.commands)
        fill(&base.apps, extra.apps)
        fill(&base.panes, extra.panes)
        fill(&base.customCommands, extra.customCommands)
        fill(&base.systemActions, extra.systemActions)
        fill(&base.windowCommands, extra.windowCommands)
        fill(&base.quicklinks, extra.quicklinks)
        fill(&base.quickActions, extra.quickActions)
        fill(&base.appleShortcuts, extra.appleShortcuts)
        fill(&base.snippets, extra.snippets)
        fill(&base.extensionCommands, extra.extensionCommands)
        fill(&base.windowLayouts, extra.windowLayouts)
        fill(&base.windowRooms, extra.windowRooms)
        fill(&base.customWindowSizes, extra.customWindowSizes)
        return base
    }
}
