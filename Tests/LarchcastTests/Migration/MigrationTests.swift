import CryptoKit
import Foundation
import SQLite3
import Testing

@testable import Larchcast

@MainActor
struct MigrationTests {
    private let spelling = HotKeySpelling(characters: [40: "k", 49: " "], hyperModifiers: nil)
    private let escape = KeyShortcut(carbonKeyCode: 53, carbonModifiers: 4096)
    private let space = KeyShortcut(carbonKeyCode: 49, carbonModifiers: 256)
    private let k = KeyShortcut(carbonKeyCode: 40, carbonModifiers: 256 | 2048)
    private let alfredChord = KeyShortcut(carbonKeyCode: 49, carbonModifiers: 256 + 4096)
    private let alfredClipboardChord = KeyShortcut(carbonKeyCode: 9, carbonModifiers: 256 + 4096)

    private var comboSpace: HotKeyBinding { .combo(space) }
    private var comboK: HotKeyBinding { .combo(k) }
    private var comboEscape: HotKeyBinding { .combo(escape) }

    private func tinycastSupportDirectory(home: URL) -> URL {
        LegacyDataLocations.tinycastSupportDirectories(home: home)[0]
    }

    private func tinycastPreferencesPlist(home: URL) -> URL {
        LegacyDataLocations.preferencesPlist(
            bundleID: LegacyDataLocations.tinycastBundleIDs[0], home: home)
    }

    // MARK: - Discovery

    @Test func discoveryFindsEverySupportedSourceAndNothingElse() throws {
        let scratch = try ScratchDirectory("discovery")
        let home = scratch.url.appending(path: "home", directoryHint: .isDirectory)
        try writeJSON(["general": ["showInMenuBar": false]], to: home.appending(path: ".config/tinycast/settings.json"))
        try createDirectory(tinycastSupportDirectory(home: home))
        try writeJSON(["snippetsEnabled": true], to: home.appending(path: ".config/pipcast/settings.json"))
        try createDirectory(home.appending(path: ".config/raycast/extensions/demo"))
        try writeData(Data("RAYCFG3\n".utf8), to: home.appending(path: "Documents/export.rayconfig"))
        try createAlfredPackage(at: home.appending(path: "Library/Application Support/Alfred/Alfred.alfredpreferences"))
        try writeData(Data("not an archive".utf8), to: home.appending(path: "Documents/old.larchcast"))

        let kinds = MigrationDiscovery.discover(home: home).map(\.kind)
        #expect(kinds == [.tinycast, .raycast, .alfred, .pipcast, .backup])

        let empty = scratch.url.appending(path: "empty", directoryHint: .isDirectory)
        #expect(MigrationDiscovery.discover(home: empty).isEmpty)
    }

    @Test func aTinycastBackupIsDiscoveredOnlyWhenNoLiveTinycastExists() throws {
        let scratch = try ScratchDirectory("tinycast-backup")
        let home = scratch.url.appending(path: "home", directoryHint: .isDirectory)
        try createDirectory(home.appending(path: "Documents"))
        let archive = home.appending(path: "Documents/old.tinycast")
        try writeData(Data("placeholder".utf8), to: archive)

        let sources = MigrationDiscovery.discover(home: home)
        #expect(sources.map(\.kind) == [.tinycast])
        #expect(sources.first?.label == "Tinycast backup")
        #expect(sources.first?.files.map(resolved) == [resolved(archive)])
    }

    // MARK: - Tinycast and Pipcast live reading

    @Test func liveReadingPreservesSourcesAndReadsEveryKindOfData() async throws {
        let scratch = try ScratchDirectory("live")
        let home = scratch.url.appending(path: "home", directoryHint: .isDirectory)
        let support = tinycastSupportDirectory(home: home)
        let config = home.appending(path: ".config/tinycast/settings.json")
        let prefs = tinycastPreferencesPlist(home: home)
        let customSnippets = scratch.url.appending(path: "MySnippets", directoryHint: .isDirectory)
        try createDirectory(support)
        try createDirectory(home.appending(path: "Library/Preferences"))

        try writeData(Data("Outside snippet".utf8), to: customSnippets.appending(path: "Outside.md"))
        try writeData(Data("Legacy snippet".utf8), to: support.appending(path: "Snippets/Legacy.md"))
        try writeData(Data("A note body".utf8), to: support.appending(path: "Notes/Welcome.md"))
        try writeJSON(["🔥", "✅"], to: support.appending(path: "emoji-pinned.json"))
        let visit = LauncherVisit(anchor: Date(timeIntervalSince1970: 1_700_000_000), openedAt: Date(timeIntervalSince1970: 1_700_000_100), searchTerms: ["safe"])
        try writeEncodable(["com.apple.Safari": visit], to: support.appending(path: "launcher-ranking.json"))
        try writeEncodable([FrequentEmoji(glyph: "🔥", count: 4, lastUsed: Date(timeIntervalSince1970: 1_700_000_100))], to: support.appending(path: "emoji-frequency.json"))
        try writeEncodable([CalcHistoryEntry(id: UUID(), expression: "1+1", result: "2", createdAt: Date(timeIntervalSince1970: 1_700_000_100))], to: support.appending(path: "calculator-history.json"))

        try writeJSON([
            "general": ["showInMenuBar": false, "launcherShortcut": "cmd+space"],
            "applications": ["searchScopes": ["/Applications", "/opt/homebrew/bin"]],
            "snippets": ["folder": customSnippets.path],
            "snippetsEnabled": true,
            "extensionsEnabled": true,
            "calendarEnabled": false,
            "ai": ["providerKeys": ["openai": true], "installed": ["codex": true]],
            "mcp": ["servers": ["local": true]],
        ], to: config)
        let customCommandID = UUID()
        try writePlist([
            "favoriteApps": ["com.apple.Safari"],
            "launcherAliases": ["com.apple.Safari": "s"],
            "hiddenLauncherItems": ["com.apple.Mail"],
            "hiddenLauncherKinds": ["calendar"],
            "hotkey.togglePalette": try bindingJSON(comboK),
            "hotkey.customCommand.\(customCommandID.uuidString.lowercased())": try bindingJSON(comboEscape),
            "quickActionsEnabled": true,
        ], to: prefs)
        try makeQuicklinkDatabase(at: support.appending(path: "quicklinks.sqlite3"))
        try makeClipboardDatabase(at: support.appending(path: "clipboard.sqlite3"))
        try makeExtension(at: support.appending(path: "extensions/demo"), scriptPermissions: 0o644)

        let before = try snapshot(home)
        let sources = MigrationDiscovery.discover(home: home)
        let tinycast = try #require(sources.first { $0.kind == .tinycast })
        #expect(tinycast.files.map(resolved).contains(resolved(config)))
        #expect(tinycast.files.map(resolved).contains(resolved(prefs)))

        let workspace = scratch.url.appending(path: "workspace", directoryHint: .isDirectory)
        let outcome = await MigrationPlanBuilder.build(
            sources: [tinycast], passphrase: nil, workspace: workspace, spelling: spelling)
        let plan: MigrationPlan
        switch outcome {
        case .plan(let value): plan = value
        case .needsPassphrase, .failed: Issue.record("expected a plan, got \(outcome)"); return
        }

        let payload = plan.payload
        #expect(payload.settings?.showInMenuBar == false)
        #expect(payload.settings?.searchScopes == ["/Applications", "/opt/homebrew/bin"])
        #expect(payload.hotkeys?.togglePalette == comboSpace)
        #expect(payload.hotkeys?.customCommands?[customCommandID.uuidString.lowercased()] == comboEscape)
        #expect(payload.favoriteApps == ["com.apple.Safari"])
        #expect(payload.launcherAliases?["com.apple.Safari"] == "s")
        #expect(payload.hiddenLauncherItems == ["com.apple.Mail"])
        #expect(payload.hiddenLauncherKinds == ["calendar"])
        #expect(payload.quicklinks?.first?.quicklink.name == "Docs")
        #expect(payload.clipboard?.first?.text == "copied")
        #expect(payload.pinnedEmoji?.count == 2)
        #expect(payload.learning?.ranking?.count == 1)
        #expect(payload.learning?.emoji?.count == 1)
        #expect(payload.learning?.calculator?.count == 1)
        #expect(payload.customFolders?.snippetsFolder == customSnippets.path)
        #expect(payload.snippets == nil, "a chosen custom folder's files are the content, so legacy Snippets are not copied")
        #expect(payload.notes?.map(\.title) == ["Welcome"])
        #expect(payload.extensions?.first?.installed.manifest.name == "demo")
        #expect(payload.capabilitySwitches == [.snippets, .extensions, .quickActions])
        #expect(payload.keychainItems.contains(MigrationKeychainHints.all[0]))
        #expect(payload.keychainItems.contains(MigrationKeychainHints.all[3]))
        #expect(plan.danger.executableCommands == 0)
        #expect(plan.danger.extensionInstalls == 1)
        #expect(plan.danger.capabilitySwitches == [.snippets, .extensions, .quickActions])

        // The reader must not touch sources, including extension script permissions and SQLite sidecars.
        let after = try snapshot(home)
        #expect(after == before)
        let mode = try FileManager.default.attributesOfItem(atPath: support.appending(path: "extensions/demo/hello.js").path)[.posixPermissions] as? NSNumber
        #expect(mode?.intValue == 0o644)
        #expect(!FileManager.default.fileExists(atPath: support.appending(path: "quicklinks.sqlite3-wal").path))
    }

    @Test func customFolderInsideTheLegacyDataFolderIsSkippedInFavourOfCopiedFiles() async throws {
        let scratch = try ScratchDirectory("inside-folder")
        let home = scratch.url.appending(path: "home", directoryHint: .isDirectory)
        let support = tinycastSupportDirectory(home: home)
        let inside = support.appending(path: "Snippets")
        try createDirectory(inside)
        try writeData(Data("Inside snippet".utf8), to: inside.appending(path: "Hello.md"))
        let config = home.appending(path: ".config/tinycast/settings.json")
        try writeJSON(["snippets": ["folder": inside.path]], to: config)

        let source = MigrationSource(kind: .tinycast, label: "Tinycast", url: config, files: [config], directories: [support])
        let snapshotBefore = try snapshot(home)
        let outcome = await MigrationPlanBuilder.build(
            sources: [source], passphrase: nil, workspace: scratch.url.appending(path: "w"), spelling: spelling)
        guard case .plan(let plan) = outcome else { Issue.record("expected plan"); return }
        #expect(plan.payload.customFolders == nil)
        #expect(plan.payload.snippets?.map(\.name) == ["Hello"])
        #expect(plan.skipped.contains { $0.contains("its files were copied instead") })
        #expect(try snapshot(home) == snapshotBefore)
    }

    @Test func settingsWithoutLiveDataStillCopiesDefaultSnippetAndNoteFolders() async throws {
        let scratch = try ScratchDirectory("folders-only")
        let home = scratch.url.appending(path: "home", directoryHint: .isDirectory)
        let support = home.appending(path: "Library/Application Support/io.github.msarheed.pipcast.app")
        try writeData(Data("Snippet body".utf8), to: support.appending(path: "Snippets/One.md"))
        try writeData(Data("Note body".utf8), to: support.appending(path: "Notes/Two.md"))
        let source = MigrationSource(kind: .pipcast, label: "Pipcast", url: support, directories: [support])
        let outcome = await MigrationPlanBuilder.build(
            sources: [source], passphrase: nil, workspace: scratch.url.appending(path: "w"), spelling: spelling)
        guard case .plan(let plan) = outcome else { Issue.record("expected plan"); return }
        #expect(plan.payload.snippets?.map(\.name) == ["One"])
        #expect(plan.payload.notes?.map(\.title) == ["Two"])
    }

    @Test func corruptSettingsIsSkippedWhileTheRestOfTheSourceIsRead() async throws {
        let scratch = try ScratchDirectory("corrupt-settings")
        let home = scratch.url.appending(path: "home", directoryHint: .isDirectory)
        let support = tinycastSupportDirectory(home: home)
        let config = home.appending(path: ".config/tinycast/settings.json")
        try writeData(Data("Not .md".utf8), to: support.appending(path: "Snippets/Bad.txt"))
        try writeData(Data("Good note".utf8), to: support.appending(path: "Notes/Good.md"))
        try writeData(Data("{ not json".utf8), to: config)
        let source = MigrationSource(kind: .tinycast, label: "Tinycast", url: config, files: [config], directories: [support])
        let outcome = await MigrationPlanBuilder.build(
            sources: [source], passphrase: nil, workspace: scratch.url.appending(path: "w"), spelling: spelling)
        guard case .plan(let plan) = outcome else { Issue.record("expected plan"); return }
        #expect(plan.skipped.contains { $0.contains("settings.json") })
        #expect(plan.payload.notes?.map(\.title) == ["Good"])
        #expect(plan.payload.settings == nil)
    }

    // MARK: - Raycast

    @Test func raycastExportNeedsItsPassphraseAndMapsItsContents() async throws {
        let scratch = try ScratchDirectory("raycast")
        let home = scratch.url.appending(path: "home", directoryHint: .isDirectory)
        let export = home.appending(path: "Documents/raycast.rayconfig")
        try writeData(try RaycastExportFixture(payload: [
            "settings": ["general": ["hyperKeyCode": "left_option", "hyperKeyIncludeShift": true], "commands": []],
            "snippets": ["snippets": [["title": "Signature", "text": "Sam", "keyword": "!sig"]]],
        ]).file, to: export)
        let extensionsRoot = home.appending(path: ".config/raycast/extensions")
        let root = extensionsRoot.appending(path: "demo")
        try makeExtension(at: root)
        let scriptDir = home.appending(path: ".config/raycast/script-commands")
        try writeData(Data("#!/bin/bash\n# @raycast.schemaVersion 1\n# @raycast.title Hello Script\n# @raycast.mode compact\necho hi\n".utf8), to: scriptDir.appending(path: "hello.sh"))

        let before = try snapshot(home)
        let source = MigrationSource(kind: .raycast, label: "Raycast", url: export, files: [export], directories: [extensionsRoot, scriptDir], needsPassphrase: true)
        let workspace = scratch.url.appending(path: "w", directoryHint: .isDirectory)

        let missing = await MigrationPlanBuilder.build(sources: [source], passphrase: nil, workspace: workspace, spelling: spelling)
        guard case .needsPassphrase(let needed, let message) = missing else { Issue.record("expected passphrase request"); return }
        #expect(resolved(needed.url) == resolved(export))
        #expect(message == nil)

        let wrong = await MigrationPlanBuilder.build(sources: [source], passphrase: "wrong", workspace: workspace, spelling: spelling)
        guard case .needsPassphrase(_, let wrongMessage) = wrong else { Issue.record("expected passphrase retry"); return }
        #expect(wrongMessage != nil)

        let outcome = await MigrationPlanBuilder.build(sources: [source], passphrase: RaycastExportFixture.passphrase, workspace: workspace, spelling: spelling)
        guard case .plan(let plan) = outcome else { Issue.record("expected plan"); return }
        #expect(plan.payload.settings?.hyperKey == HyperKeyPhysicalKey.leftOption.rawValue)
        #expect(plan.payload.snippets?.map(\.name) == ["Signature"])
        #expect(plan.payload.extensions?.map(\.installed.manifest.name) == ["demo"])
        #expect(plan.payload.customCommands?.contains { $0.name == "Hello Script" } == true)
        #expect(plan.skipped.contains { $0.contains("Raycast shortcuts") } == false)
        #expect(try snapshot(home) == before)
    }

    @Test func corruptRaycastExportIsReportedAndNeverOpensThePassphrasePromptAgain() async throws {
        let scratch = try ScratchDirectory("raycast-corrupt")
        let export = scratch.url.appending(path: "bad.rayconfig")
        try writeData(Data("RAYCFG3\nnot an export".utf8), to: export)
        let source = MigrationSource(kind: .raycast, label: "Raycast", url: export, files: [export], needsPassphrase: true)
        let outcome = await MigrationPlanBuilder.build(
            sources: [source], passphrase: "12345678", workspace: scratch.url.appending(path: "w"), spelling: spelling)
        switch outcome {
        case .failed(let messages): #expect(!messages.isEmpty)
        default: Issue.record("expected failure, got \(outcome)")
        }
    }

    // MARK: - Alfred

    @Test func alfredPackageMapsScopesHotkeysSnippetsQuicklinksAndWorkflows() async throws {
        let scratch = try ScratchDirectory("alfred")
        let package = scratch.url.appending(path: "Alfred.alfredpreferences", directoryHint: .isDirectory)
        try createAlfredPackage(at: package, full: true)
        let before = try snapshot(package)
        #expect(MigrationDiscovery.discover(home: scratch.url.appending(path: "home")).isEmpty)
        let source = MigrationSource(kind: .alfred, label: "Alfred", url: package, directories: [package])
        let outcome = await MigrationPlanBuilder.build(
            sources: [source], passphrase: nil, workspace: scratch.url.appending(path: "w"), spelling: spelling)
        guard case .plan(let plan) = outcome else { Issue.record("expected plan"); return }
        let payload = plan.payload
        #expect(payload.settings?.searchScopes == ["/Applications", "~/Developer/Applications", "/opt/homebrew/bin"])
        #expect(payload.hotkeys?.togglePalette == .combo(alfredChord))
        #expect(payload.hotkeys?.commands?[CommandID.clipboardHistory.rawValue] == .combo(alfredClipboardChord))
        #expect(payload.snippets?.map(\.name) == ["Alpha", "Zulu"])
        #expect(payload.snippets?.first?.keyword == "!sig")
        let alpha = try #require(payload.snippets?.first)
        let context = SnippetTemplateEngine.ExpansionContext(
            clipboardHistory: ["clipped"], selection: "", now: Date(timeIntervalSince1970: 0),
            calendar: Calendar(identifier: .gregorian), locale: Locale(identifier: "en_US_POSIX"),
            timeZone: TimeZone(secondsFromGMT: 0) ?? .current, makeUUID: { "uuid" })
        #expect(SnippetTemplateEngine.expand(text: alpha.text, context: context).text == "Built 1970-01-01")
        #expect(payload.quicklinks?.contains { $0.quicklink.name == "GitHub" && $0.alias == "gh" && $0.quicklink.link.contains("{argument}") } == true)
        #expect(payload.quicklinks?.contains { $0.quicklink.link == "https://example.com/welcome" } == true)
        #expect(payload.launcherAliases?.contains { $0.value == "gh" } == true)
        #expect(payload.customCommands?.contains { $0.name.contains("Copy") } == true)
        #expect(plan.skipped.contains { $0.contains("tiktok") })
        #expect(plan.danger.executableCommands == payload.customCommands?.count ?? 0)
        #expect(try snapshot(package) == before)
    }

    // MARK: - Backups

    @Test func formatOnePipcastArchiveImportsSettingsSnippetsNotesQuicklinksAndHotkeys() async throws {
        let scratch = try ScratchDirectory("backup")
        let home = scratch.url.appending(path: "home", directoryHint: .isDirectory)
        let archive = home.appending(path: "Documents/old.pipcast")
        try createDirectory(home.appending(path: "Documents"))
        let linkID = UUID()
        try makeBackupArchive(at: archive, format: 1, linkID: linkID)
        let before = try snapshot(home)

        let sources = MigrationDiscovery.discover(home: home)
        let source = try #require(sources.first { $0.kind == .backup })
        #expect(source.files.map(resolved) == [resolved(archive)])
        let outcome = await MigrationPlanBuilder.build(
            sources: [source], passphrase: nil, workspace: scratch.url.appending(path: "w", directoryHint: .isDirectory), spelling: spelling)
        guard case .plan(let plan) = outcome else { Issue.record("expected plan"); return }
        let payload = plan.payload
        #expect(payload.settings?.showInMenuBar == true)
        #expect(payload.hotkeys?.togglePalette == comboSpace)
        #expect(payload.favoriteApps == ["com.apple.Safari"])
        #expect(payload.launcherAliases?["com.apple.Safari"] == "s")
        #expect(payload.snippets?.map(\.name) == ["Greeting"])
        #expect(payload.notes?.map(\.title) == ["Welcome"])
        #expect(payload.clipboard?.first?.text == "saved clip")
        #expect(payload.quicklinks?.first?.quicklink.id == linkID)
        #expect(
            payload.hotkeys?.quicklinks?[linkID.uuidString.lowercased()]
                == .combo(KeyShortcut(carbonKeyCode: 40, carbonModifiers: 256 | 2048)))
        #expect(payload.customCommands?.first?.name == "List Files")
        #expect(plan.danger.executableCommands == 1)
        #expect(plan.skipped.contains { $0.contains("window") == false && $0.contains("layout") == false } || plan.skipped.isEmpty)
        #expect(try snapshot(home) == before)
    }

    @Test func wrongBackupFormatOrExtensionIsReported() async throws {
        let scratch = try ScratchDirectory("backup-format")
        let home = scratch.url.appending(path: "home", directoryHint: .isDirectory)
        let archive = home.appending(path: "Documents/old.larchcast")
        try createDirectory(home.appending(path: "Documents"))
        try makeBackupArchive(at: archive, format: 1, linkID: UUID())
        let source = MigrationSource(kind: .backup, label: "old.larchcast", url: archive, files: [archive])
        let outcome = await MigrationPlanBuilder.build(
            sources: [source], passphrase: nil, workspace: scratch.url.appending(path: "w"), spelling: spelling)
        switch outcome {
        case .failed(let messages): #expect(messages.contains { $0.contains("old.larchcast") })
        default: Issue.record("expected failure for a format 1 file named .larchcast")
        }

        let corrupt = home.appending(path: "Documents/broken.larchcast")
        try writeData(Data("not a backup".utf8), to: corrupt)
        let corruptSource = MigrationSource(kind: .backup, label: "broken.larchcast", url: corrupt, files: [corrupt])
        let corruptOutcome = await MigrationPlanBuilder.build(
            sources: [corruptSource], passphrase: nil, workspace: scratch.url.appending(path: "w2"), spelling: spelling)
        switch corruptOutcome {
        case .failed(let messages): #expect(!messages.isEmpty)
        default: Issue.record("expected corrupt archive failure")
        }
    }

    // MARK: - Merge, conflicts and first source wins

    @Test func conflictingSourcesMergeFieldByFieldAndReportEachConflict() async throws {
        let scratch = try ScratchDirectory("merge")
        let home = scratch.url.appending(path: "home", directoryHint: .isDirectory)
        let tinySupport = tinycastSupportDirectory(home: home)
        let tinyPreferences = tinycastPreferencesPlist(home: home)
        let pipSupport = home.appending(path: "Library/Application Support/io.github.msarheed.pipcast.app")
        let tinyConfig = home.appending(path: ".config/tinycast/settings.json")
        let pipConfig = home.appending(path: ".config/pipcast/settings.json")
        try writeJSON(["general": ["showInMenuBar": false], "applications": ["searchScopes": ["/Applications"]], "snippetsEnabled": true], to: tinyConfig)
        try writeJSON(["general": ["showInMenuBar": true, "popToRootSeconds": 30], "applications": ["searchScopes": ["/opt"]], "extensionsEnabled": true], to: pipConfig)
        try writeData(Data("Tiny body".utf8), to: tinySupport.appending(path: "Snippets/Same.md"))
        try writeData(Data("Pip body".utf8), to: pipSupport.appending(path: "Snippets/Same.md"))
        try writeData(Data("Shared note".utf8), to: tinySupport.appending(path: "Notes/Shared.md"))
        try writeData(Data("Shared note".utf8), to: pipSupport.appending(path: "Notes/Shared.md"))
        try writePlist(["hotkey.togglePalette": try bindingJSON(comboK)], to: tinyPreferences)
        try writePlist(["hotkey.togglePalette": try bindingJSON(comboSpace)], to: home.appending(path: "Library/Preferences/io.github.msarheed.pipcast.app.plist"))

        let tiny = MigrationSource(kind: .tinycast, label: "Tinycast", url: tinyConfig, files: [tinyConfig, tinyPreferences], directories: [tinySupport])
        let pip = MigrationSource(kind: .pipcast, label: "Pipcast", url: pipConfig, files: [pipConfig, home.appending(path: "Library/Preferences/io.github.msarheed.pipcast.app.plist")], directories: [pipSupport])
        let outcome = await MigrationPlanBuilder.build(
            sources: [tiny, pip], passphrase: nil, workspace: scratch.url.appending(path: "w"), spelling: spelling)
        guard case .plan(let plan) = outcome else { Issue.record("expected plan"); return }
        #expect(plan.payload.settings?.showInMenuBar == false)
        #expect(plan.payload.settings?.popToRootSeconds == 30)
        #expect(plan.payload.settings?.searchScopes == ["/Applications"])
        #expect(plan.payload.hotkeys?.togglePalette == comboK)
        #expect(plan.payload.snippets?.count == 1)
        #expect(plan.payload.snippets?.first?.text == "Tiny body")
        #expect(plan.payload.notes?.count == 1)
        #expect(plan.payload.capabilitySwitches == [.snippets, .extensions])
        #expect(plan.conflicts.contains { $0.contains("showInMenuBar") })
        #expect(plan.conflicts.contains { $0.contains("searchScopes") })
        #expect(plan.conflicts.contains { $0.contains("Same") })
        #expect(plan.conflicts.contains { $0.contains("Shortcut for Launcher") })
        #expect(plan.conflicts.count >= 4)
    }

    // MARK: - Marker, keychain hints and permission gating

    @Test func markerIsOneShotAndMissingAfterRemoval() throws {
        let scratch = try ScratchDirectory("marker")
        let store = MigrationMarkerStore(fileURL: scratch.url.appending(path: "migration.json"))
        #expect(!store.hasCompleted)
        let result = MigrationResult(
            completedAt: Date(timeIntervalSince1970: 1_700_000_000), sources: ["Tinycast"],
            counts: MigrationCounts(), conflicts: [], skipped: [], keychainItems: ["MCP secrets"],
            redialGrants: MigrationGrants.redial)
        try store.save(result.marker)
        #expect(store.hasCompleted)
        let loaded = try #require(store.load())
        #expect(loaded == result.marker)
        store.remove()
        #expect(!store.hasCompleted)
        try writeData(Data("not json".utf8), to: store.fileURL)
        #expect(!store.hasCompleted)
    }

    @Test func keychainHintsListWhatTheOldAppHeldWithoutReadingASecret() {
        let settings = Data(#"{"ai":{"providerKeys":{"openai":true},"installed":{"codex":true}},"mcp":{"servers":{}}}"#.utf8)
        let hints = MigrationKeychainHints.hints(settingsJSON: settings)
        #expect(hints.contains(MigrationKeychainHints.all[0]))
        #expect(hints.contains(MigrationKeychainHints.all[1]))
        #expect(hints.contains(MigrationKeychainHints.all[2]))
        #expect(hints.contains(MigrationKeychainHints.all[3]))
        #expect(MigrationKeychainHints.hints(settingsJSON: nil).isEmpty)
        #expect(MigrationKeychainHints.hints(settingsJSON: Data("{}".utf8)).isEmpty)
    }

    @Test func theOneConfirmationGatesCommandsExtensionsAndCapabilitySwitches() throws {
        var payload = MigrationPayload()
        var settings = SettingsBackup.SettingsData()
        settings.snippetsShowInLauncher = true
        settings.customCommandsEnabled = true
        payload.settings = settings
        payload.capabilitySwitches = [.snippets, .extensions, .calendar]
        payload.customCommands = [CustomCommand(name: "Run", command: "echo hi")]
        payload.extensions = [
            MigrationExtension(
                installed: InstalledExtension(
                    manifest: try demoManifest(), directory: URL(filePath: "/tmp/demo"),
                    installedAt: nil), supportRoot: nil)
        ]

        #expect(MigrationApplier.settingsForApplication(payload, allowDangerous: false)?.customCommandsEnabled == nil)
        #expect(MigrationApplier.settingsForApplication(payload, allowDangerous: false)?.snippetsShowInLauncher == true)
        #expect(MigrationApplier.capabilitiesForApplication(payload, allowDangerous: false).isEmpty)
        #expect(MigrationApplier.commandsToApply(payload, allowDangerous: false).isEmpty)
        #expect(MigrationApplier.extensionsToApply(payload, allowDangerous: false).isEmpty)

        #expect(MigrationApplier.settingsForApplication(payload, allowDangerous: true)?.customCommandsEnabled == true)
        #expect(MigrationApplier.capabilitiesForApplication(payload, allowDangerous: true) == [.snippets, .extensions, .calendar, .customCommands])
        #expect(MigrationApplier.commandsToApply(payload, allowDangerous: true).count == 1)
        #expect(MigrationApplier.extensionsToApply(payload, allowDangerous: true).count == 1)
    }

    @Test func previewCountsCoverEveryCategoryWithoutApplyingAnything() throws {
        var payload = MigrationPayload()
        var settings = SettingsBackup.SettingsData()
        settings.showInMenuBar = false
        settings.searchScopes = ["/Applications", "/opt"]
        payload.settings = settings
        payload.hotkeys = SettingsBackup.HotkeyBackup(togglePalette: comboSpace, commands: [CommandID.clipboardHistory.rawValue: comboK])
        payload.favoriteApps = ["com.apple.Safari"]
        payload.launcherAliases = ["s": "safari"]
        payload.snippets = [Snippet(name: "One", text: "Body")]
        payload.notes = [MigrationNote(title: "Note", body: "Body")]
        payload.clipboard = [ClipboardItem(id: UUID(), kind: .text, text: "clip", imagePath: nil, createdAt: Date(), sourceBundleID: nil, pinnedAt: nil)]
        payload.quicklinks = [MigrationQuicklink(quicklink: Quicklink(name: "Link", link: "https://example.com"), alias: nil)]
        payload.customCommands = [CustomCommand(name: "Cmd", command: "echo hi")]
        payload.extensions = [MigrationExtension(installed: InstalledExtension(manifest: try demoManifest(), directory: URL(filePath: "/tmp/demo"), installedAt: nil), supportRoot: URL(filePath: "/tmp/support"))]
        payload.learning = MigrationLearning(ranking: ["a": LauncherVisit(anchor: Date(), openedAt: Date(), searchTerms: [])])
        payload.hiddenLauncherItems = ["com.apple.Mail"]
        payload.pinnedEmoji = ["🔥"]
        payload.customFolders = MigrationCustomFolders(snippetsFolder: "/tmp/snips", notesFolder: nil)

        let counts = payload.previewCounts
        #expect(counts.settings == 3)
        #expect(counts.searchScopes == 2)
        #expect(counts.hotkeys == 2)
        #expect(counts.favorites == 1)
        #expect(counts.aliases == 1)
        #expect(counts.snippets == 1)
        #expect(counts.notes == 1)
        #expect(counts.clipboard == 1)
        #expect(counts.quicklinks == 1)
        #expect(counts.customCommands == 1)
        #expect(counts.extensions == 1)
        #expect(counts.extensionData == 1)
        #expect(counts.learning == 1)
        #expect(counts.hiddenItems == 1)
        #expect(counts.pinnedEmoji == 1)
    }

    @Test func extensionStoreAndMetadataAdoptionNeverOverwriteAChangedLocalValue() async throws {
        let scratch = try ScratchDirectory("extension-adopt")
        let staging = scratch.url.appending(path: "staging", directoryHint: .isDirectory)
        let storageDir = scratch.url.appending(path: "extension-data", directoryHint: .isDirectory)
        try createDirectory(staging)
        let oldChannel = scratch.url.appending(path: "old-data", directoryHint: .isDirectory)
        let oldStorage = ExtensionStorage(directory: oldChannel)
        oldStorage.setLocalStorage(extension: "demo", key: "token", value: .string("value"))
        oldStorage.flush()
        let source = oldChannel.appending(path: "demo.json")

        let storage = ExtensionStorage(directory: storageDir)
        #expect(storage.isUntouched("demo"))
        let staged = try #require(try await ExtensionStorage.stageExternalStore(from: source, in: staging))
        #expect(FileManager.default.fileExists(atPath: source.path), "staging copies, never moves")
        try storage.adoptStagedStore(staged, for: "demo")
        #expect(!storage.isUntouched("demo"))
        #expect(storage.localStorageValue(extension: "demo", key: "token")?.jsonValue as? String == "value")

        // A local change before adoption makes the stage inert instead of overwriting it.
        let secondStaged = try #require(try await ExtensionStorage.stageExternalStore(from: source, in: staging))
        storage.setLocalStorage(extension: "demo", key: "token", value: .string("local-change"))
        try storage.adoptStagedStore(secondStaged, for: "demo")
        #expect(storage.localStorageValue(extension: "demo", key: "token")?.jsonValue as? String == "local-change")

        let metaDir = scratch.url.appending(path: "meta", directoryHint: .isDirectory)
        let metaURL = metaDir.appending(path: "extension-commands.json")
        let metadata = ExtensionCommandMetadataStore(fileURL: metaURL)
        var old = ExtensionCommandMetadata()
        old.subtitle = "Old subtitle"
        var stale = ExtensionCommandMetadata()
        stale.subtitle = "Stale"
        let prepared = try #require(try await metadata.prepareExternalMetadata(["hello": old], for: "demo"))
        #expect(metadata.isCurrent(prepared))
        try metadata.adoptPreparedMetadata(prepared)
        #expect(metadata.metadata(extension: "demo", command: "hello").subtitle == "Old subtitle")
        let next = try #require(try await metadata.prepareExternalMetadata(["hello": stale], for: "other"))
        metadata.setSubtitle("Local subtitle", extension: "other", command: "hello")
        #expect(!metadata.isCurrent(next))
        #expect(throws: CancellationError.self) { try metadata.adoptPreparedMetadata(next) }
        #expect(metadata.metadata(extension: "demo", command: "hello").subtitle == "Old subtitle")
        #expect(metadata.metadata(extension: "other", command: "hello").subtitle == "Local subtitle")
        let duplicate = try await metadata.prepareExternalMetadata(["hello": stale], for: "demo")
        #expect(duplicate == nil)
    }

    @Test func liveExtensionDataIsNeverModifiedAndInvalidStoreFailsStaging() async throws {
        let scratch = try ScratchDirectory("bad-store")
        let staging = scratch.url.appending(path: "staging", directoryHint: .isDirectory)
        try createDirectory(staging)
        let bad = scratch.url.appending(path: "bad.json")
        try writeData(Data("not json".utf8), to: bad)
        do {
            _ = try await ExtensionStorage.stageExternalStore(from: bad, in: staging)
            Issue.record("invalid JSON should not stage")
        } catch {}
        let missing = scratch.url.appending(path: "missing.json")
        #expect(try await ExtensionStorage.stageExternalStore(from: missing, in: staging) == nil)
    }
}

// MARK: - Fixtures

private func resolved(_ url: URL) -> URL {
    url.resolvingSymlinksInPath()
}

private func writeData(_ data: Data, to url: URL) throws {
    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try data.write(to: url, options: .atomic)
}

private func writeJSON(_ object: Any, to url: URL) throws {
    try writeData(try JSONSerialization.data(withJSONObject: bridged(object), options: [.sortedKeys]), to: url)
}

private func bridged(_ value: Any) -> Any {
    if let dictionary = value as? [String: Any] {
        let result = NSMutableDictionary()
        for (key, item) in dictionary { result[key] = bridged(item) }
        return result
    }
    if let array = value as? [Any] {
        let result = NSMutableArray()
        for item in array { result.add(bridged(item)) }
        return result
    }
    return value
}

private func writeEncodable<Value: Encodable>(_ value: Value, to url: URL) throws {
    try writeData(try JSONEncoder().encode(value), to: url)
}

private func writePlist(_ object: [String: Any], to url: URL) throws {
    let data = try PropertyListSerialization.data(
        fromPropertyList: bridged(object), format: .xml, options: 0)
    try writeData(data, to: url)
}

private func createDirectory(_ url: URL) throws {
    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
}

private func bindingJSON(_ binding: HotKeyBinding) throws -> String {
    String(decoding: try JSONEncoder().encode(binding), as: UTF8.self)
}

private func makeExtension(at directory: URL, scriptPermissions: Int = 0o755) throws {
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    let manifest: [String: Any] = [
        "name": "demo", "title": "Demo", "description": "Test extension", "author": "Tester",
        "commands": [["name": "hello", "title": "Hello", "mode": "no-view"]],
    ]
    try JSONSerialization.data(withJSONObject: manifest).write(to: directory.appending(path: "package.json"))
    let script = directory.appending(path: "hello.js")
    try Data("export default async function() {}".utf8).write(to: script)
    try FileManager.default.setAttributes([.posixPermissions: scriptPermissions], ofItemAtPath: script.path)
}

private func demoManifest() throws -> ExtensionManifest {
    let directory = FileManager.default.temporaryDirectory.appending(path: "migration-manifest-\(UUID().uuidString)")
    try makeExtension(at: directory)
    let manifest = try ExtensionManifest.load(directory: directory)
    try FileManager.default.removeItem(at: directory)
    return manifest
}

private struct FixtureError: Error {}

private func snapshot(_ directory: URL) throws -> [String: Data] {
    var result: [String: Data] = [:]
    let keys: [URLResourceKey] = [.isRegularFileKey, .contentModificationDateKey]
    guard let enumerator = FileManager.default.enumerator(at: directory, includingPropertiesForKeys: keys) else {
        throw FixtureError()
    }
    for case let url as URL in enumerator {
        let values = try url.resourceValues(forKeys: Set(keys))
        guard values.isRegularFile == true else { continue }
        let relative = String(url.path.dropFirst(directory.path.count))
        var entry = try Data(contentsOf: url)
        let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
        let mode = (attributes[.posixPermissions] as? NSNumber)?.intValue ?? 0
        entry.append(contentsOf: "\nMODE:\(mode)\n".utf8)
        if let date = values.contentModificationDate {
            entry.append(contentsOf: "DATE:\(date.timeIntervalSince1970)".utf8)
        }
        result[relative] = entry
    }
    return result
}

private func makeQuicklinkDatabase(at url: URL) throws {
    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    var db: OpaquePointer?
    guard sqlite3_open(url.path, &db) == SQLITE_OK else { throw FixtureError() }
    defer { sqlite3_close_v2(db) }
    let schema = """
        CREATE TABLE quicklinks(
          id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL, link TEXT NOT NULL,
          open_with TEXT, icon TEXT, in_root_search INTEGER NOT NULL DEFAULT 1,
          pinned_at REAL, created_at REAL NOT NULL, is_enabled INTEGER NOT NULL DEFAULT 1
        );
        INSERT INTO quicklinks(id,name,link,open_with,icon,in_root_search,pinned_at,created_at,is_enabled)
        VALUES('\(UUID().uuidString)', 'Docs', 'https://example.com/docs', NULL, NULL, 1, NULL, 1700000000, 1);
        """
    guard sqlite3_exec(db, schema, nil, nil, nil) == SQLITE_OK else { throw FixtureError() }
}

private func makeClipboardDatabase(at url: URL) throws {
    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    var db: OpaquePointer?
    guard sqlite3_open(url.path, &db) == SQLITE_OK else { throw FixtureError() }
    defer { sqlite3_close_v2(db) }
    let schema = """
        CREATE TABLE items(
          id TEXT NOT NULL UNIQUE, kind TEXT NOT NULL, text TEXT, image_path TEXT,
          created_at REAL NOT NULL, source_app TEXT, pinned_at REAL
        );
        INSERT INTO items(id,kind,text,image_path,created_at,source_app,pinned_at)
        VALUES('\(UUID().uuidString)', 'text', 'copied', NULL, 1700000000, 'com.apple.Safari', NULL);
        """
    guard sqlite3_exec(db, schema, nil, nil, nil) == SQLITE_OK else { throw FixtureError() }
}

private func createAlfredPackage(at package: URL, full: Bool = false) throws {
    try createDirectory(package.appending(path: "preferences"))
    if !full { return }
    try writePlist(["location": "Germany"], to: package.appending(path: "preferences/prefs.plist"))
    try writePlist(["hotkey": ["key": 9, "mod": 1_310_720]], to: package.appending(path: "preferences/features/clipboard/prefs.plist"))
    try writePlist(["default": ["key": 49, "mod": 1_310_720]], to: package.appending(path: "preferences/local/current/hotkey/prefs.plist"))
    try writePlist(["scope": ["/Applications/", "~/Developer/Applications", "/opt/homebrew/bin"]], to: package.appending(path: "preferences/local/current/features/defaultresults/prefs.plist"))
    try writePlist([
        "customSites": ["A": ["enabled": true, "keyword": "gh", "text": "GitHub", "url": "https://github.com/search?q={query}"]]
    ], to: package.appending(path: "preferences/features/websearch/prefs.plist"))
    try writePlist(["keyword": "tt"], to: package.appending(path: "preferences/features/websearch/tiktok/prefs.plist"))
    try writePlist(["pages": ["PAGE"], "uid": "INDEX"], to: package.appending(path: "remote/pages/pages.data"))
    try writePlist([
        "title": "Bookmarks",
        "items": [[
            "actionuid": "remote.alfred.openurl", "actionconfig": ["url": "https://example.com/welcome"],
            "buttonlabel": "Welcome", "itemuid": "1"
        ]],
    ], to: package.appending(path: "remote/pages/PAGE.data"))
    try writePlist(["snippetkeywordprefix": "!"], to: package.appending(path: "snippets/Coding/info.plist"))
    try writeJSON(["alfredsnippet": ["snippet": "Built {date:yyyy-MM-dd}", "uid": "sig", "name": "Alpha", "keyword": "sig"]], to: package.appending(path: "snippets/Coding/Alpha [sig].json"))
    try writePlist(["snippetkeywordsuffix": "z"], to: package.appending(path: "snippets/productivity/info.plist"))
    try writeJSON(["alfredsnippet": ["snippet": "Signed {clipboard:uppercase}", "uid": "sig", "name": "Zulu", "keyword": "sig"]], to: package.appending(path: "snippets/productivity/Zulu [sig].json"))
    let workflow: [String: Any] = [
        "name": "Copy", "bundleid": "", "disabled": false,
        "objects": [
            ["uid": "W-SCRIPT", "type": "alfred.workflow.action.script", "config": ["type": 0, "script": "echo {query}", "scriptfile": "", "scriptargtype": 0]],
            ["uid": "W-TRIGGER", "type": "alfred.workflow.input.keyword", "config": ["keyword": "cp", "argumenttype": 0]],
        ],
        "connections": ["W-TRIGGER": [["destinationuid": "W-SCRIPT"]]],
    ]
    try writePlist(workflow, to: package.appending(path: "workflows/user.workflow.1/info.plist"))
}

private func makeBackupArchive(at archive: URL, format: Int, linkID: UUID) throws {
    let root = archive.deletingLastPathComponent().appending(path: "bundle-\(UUID().uuidString)", directoryHint: .isDirectory)
    let bundle = BackupBundle(root: root)
    try bundle.prepare([.configuration, .quicklinks, .customCommands, .snippets, .notes, .clipboard, .learning])
    var config = SettingsBackup()
    var settings = SettingsBackup.SettingsData()
    settings.showInMenuBar = true
    config.settings = settings
    config.hotkeys = SettingsBackup.HotkeyBackup(togglePalette: .combo(KeyShortcut(carbonKeyCode: 49, carbonModifiers: 256)))
    config.favoriteApps = ["com.apple.Safari"]
    config.launcherAliases = ["com.apple.Safari": "s"]
    config.hiddenLauncherItems = ["com.apple.Mail"]
    config.pinnedEmoji = ["🔥"]
    try config.encoded().write(to: bundle.location(of: .configuration))

    var quick = SettingsBackup()
    quick.quicklinks = [Quicklink(id: linkID, name: "Docs", link: "https://example.com/docs")]
    quick.hotkeys = SettingsBackup.HotkeyBackup(quicklinks: [linkID.uuidString.lowercased(): .combo(KeyShortcut(carbonKeyCode: 40, carbonModifiers: 256 | 2048))])
    try quick.encoded().write(to: bundle.location(of: .quicklinks))

    var commands = SettingsBackup()
    commands.customCommands = [CustomCommand(name: "List Files", command: "ls")]
    try commands.encoded().write(to: bundle.location(of: .customCommands))

    try writeData(Data(SnippetMarkdownSerializer.serialize(Snippet(name: "Greeting", text: "Hello", keyword: "hi")).utf8), to: bundle.snippetsDirectory.appending(path: "Greeting.md"))
    try writeData(Data("A saved note".utf8), to: bundle.notesDirectory.appending(path: "Welcome.md"))
    let writer = try bundle.clipboardWriter()
    try writer.write(BackupClipboardItem(kind: .text, text: "saved clip", imageName: nil, createdAt: Date(timeIntervalSince1970: 1_700_000_000), sourceBundleID: "com.apple.Safari", pinnedAt: nil))
    try bundle.write(
        try BackupBundle.encoder.encode(
            ["com.apple.Safari": LauncherVisit(anchor: Date(timeIntervalSince1970: 1_700_000_000), openedAt: Date(timeIntervalSince1970: 1_700_000_100), searchTerms: ["safe"])]),
        to: bundle.learningURL(.ranking))

    var manifest = BackupManifest(appVersion: "1.0", createdAt: Date(timeIntervalSince1970: 1_700_000_000), counts: [
        "configuration": 1, "quicklinks": 1, "customCommands": 1, "snippets": 1, "notes": 1, "clipboard": 1, "learning": 1,
    ])
    manifest.format = format
    try bundle.write(try JSONEncoder().encode(manifest), to: bundle.manifestURL)
    try BackupArchive.seal(directory: root, into: archive)
    try FileManager.default.removeItem(at: root)
}

// MARK: - In-process Raycast export

private struct RaycastExportFixture {
    static let passphrase = "12345678"
    static let key = SymmetricKey(data: [
        0x6b, 0xde, 0x99, 0x5d, 0x01, 0x08, 0xcc, 0x30, 0x60, 0x25, 0xfb, 0x76, 0xb7, 0x72, 0xbf, 0x5b,
        0xbf, 0x54, 0xdd, 0x40, 0xcc, 0xc5, 0x82, 0x8e, 0x82, 0x33, 0xb5, 0xdb, 0x6f, 0xbc, 0x72, 0xeb,
    ])
    static func gzippedHeader() throws -> Data {
        let header = Data(#"{"appVersion":"2.0.5.0","encryption":{"iv":"33333333333333333333333333333333","salt":"22222222222222222222222222222222"},"schemaVersion":3}"#.utf8)
        return try Zlib.gzip(header)
    }

    let file: Data

    init(payload: [String: Any]) throws {
        let payload = try JSONSerialization.data(withJSONObject: payload, options: [.sortedKeys])
        let gzipped = try Zlib.gzip(payload)
        let nonce = try AES.GCM.Nonce(data: Data(repeating: 0x33, count: 16))
        let sealed = try AES.GCM.seal(gzipped, using: Self.key, nonce: nonce)
        let header = try Self.gzippedHeader()
        var file = Data("RAYCFG3\n".utf8)
        withUnsafeBytes(of: UInt32(header.count).littleEndian) { file.append(contentsOf: $0) }
        file.append(header)
        file.append(sealed.ciphertext)
        file.append(sealed.tag)
        self.file = file
    }
}
