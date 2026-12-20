// Modified for the Larchcast fork on 2026-12-20.
// Larchcast modifications Copyright (C) 2026 Alexander Willner.
// Based on Tinycast, Copyright (C) 2026 Abue Ammar, AGPL-3.0-or-later.
import Foundation

/// What an `Alfred.alfredpreferences` package yields, before it reaches the app.
/// See docs/features/alfred-import.md.
enum AlfredImport {
    /// A workflow that came over as a command, with the one chord it declared, if any.
    struct Command: Sendable {
        var command: CustomCommand
        var hotkey: HotKeyBinding?
    }

    struct Result: Sendable {
        var searchScopes: [String]?
        var paletteHotkey: HotKeyBinding?
        var clipboardHotkey: HotKeyBinding?
        var snippets: [Snippet]
        var quicklinks: [AlfredQuicklinkImport.Entry]
        var commands: [Command]
        /// Workflows Larchcast cannot run, and the searches whose URL only Alfred knows.
        var skippedWorkflows: Int
        var skippedSearches: [String]
    }

    /// Alfred invokes a workflow by keyword and a custom command stores none, so the keyword
    /// has to stay typeable.
    static func named(_ title: String, keyword: String?) -> String {
        guard let keyword, !keyword.isEmpty,
            title.range(of: keyword, options: .caseInsensitive) == nil
        else { return title }
        return "\(title) (\(keyword))"
    }
}

enum AlfredImportError: LocalizedError {
    case notAlfredPackage

    var errorDescription: String? {
        switch self {
        case .notAlfredPackage:
            return String(
                localized:
                    "This doesn't look like an Alfred preferences package (Alfred.alfredpreferences).")
        }
    }
}
