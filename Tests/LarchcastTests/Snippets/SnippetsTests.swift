import Foundation
import SwiftUI
import Testing

@testable import Larchcast

@Suite(.timeLimit(.minutes(1)))
@MainActor
struct SnippetsTests {
    @Test func storedIdentityIsTheSourcePathAndDecodesFromLauncherEntries() {
        let first = Self.record("/tmp/one.md", "Body", name: "Same")
        let second = Self.record("/tmp/two.md", "Body", name: "Same")

        #expect(first.id == "/tmp/one.md")
        #expect(first.id != second.id)
        #expect(StoredSnippet.id(fromEntryID: first.entryID) == first.id)
        #expect(StoredSnippet.id(fromEntryID: "quicklink:" + first.id) == nil)
    }

    @Test(arguments: [("same", true), ("same\n", false)])
    func sourceRevisionTracksExactBytes(_ content: String, _ matches: Bool) {
        #expect(
            (SnippetSourceRevision(content: "same") == SnippetSourceRevision(content: content)) == matches)
    }

    @Test func newDraftRequiresANameAndTrimsOnlyItsMetadata() {
        let draft = SnippetEditorSession(record: nil)
        #expect(draft.record == nil)
        #expect(!draft.canSave)
        #expect(draft.isEnabled)
        #expect(!draft.showsConfirmation)

        draft.name = "  Example \n"
        draft.keyword = "  !example  "
        draft.text = "  First\nSecond\n"

        #expect(draft.canSave)
        #expect(draft.snippet == Snippet(name: "Example", text: "  First\nSecond\n", keyword: "!example"))
        draft.keyword = " \n"
        #expect(draft.snippet.keyword == nil)

        draft.isSaving = true
        #expect(!draft.canSave)
        draft.isSaving = false
        draft.name = " \n"
        #expect(!draft.canSave)
    }

    @Test func editingPreservesTheOriginalRecordForRevisionChecks() {
        let original = Self.record(
            "/tmp/editor.md", "Hello", name: "Original", keyword: "!hello",
            enabled: false, showsConfirmation: true, pinned: true)
        let draft = SnippetEditorSession(record: original)

        #expect(draft.record == original)
        #expect(draft.snippet == original.snippet)
        draft.name = "Changed"
        #expect(draft.record?.snippet.name == "Original")
    }

    @Test func placeholderInsertionReplacesSelectionAndLeavesTheNextInsertionAtItsCaret() {
        let draft = SnippetEditorSession(record: Self.record("/tmp/editor.md", "Hello", name: "Original"))
        let start = draft.text.startIndex
        draft.selection = TextSelection(range: start..<draft.text.index(start, offsetBy: 2))
        draft.focusedField = .keyword

        draft.insert("{date}")
        #expect(draft.text == "{date}llo")
        #expect(draft.focusedField == .template)
        draft.insert("{time}")
        #expect(draft.text == "{date}{time}llo")
        draft.selection = nil
        draft.insert("{cursor}")
        #expect(draft.text == "{date}{time}llo{cursor}")
    }

    @Test func templateInsertsALineBreakAtAUnicodeCaretAndCyclesFocus() {
        let draft = SnippetEditorSession(record: nil)
        draft.text = "Avant 👋 après"
        let caret = draft.text.index(draft.text.startIndex, offsetBy: 7)
        draft.selection = TextSelection(range: caret..<caret)
        draft.focusedField = .template

        draft.insert("\n")
        #expect(draft.text == "Avant 👋\n après")
        draft.advanceFocus(backwards: false)
        #expect(draft.focusedField == .name)
        draft.advanceFocus(backwards: true)
        #expect(draft.focusedField == .template)
        draft.advanceFocus(backwards: true)
        #expect(draft.focusedField == .confirmation)
    }

    @Test func tagIdentityDedupesAndProposesUnusedColors() {
        let work = SnippetTag(name: "Work", color: .blue)
        let equivalent = SnippetTag(name: "  work ", color: .red)
        #expect(work.id == equivalent.id)
        let unique = SnippetTag.unique([work, equivalent, SnippetTag(name: " ", color: .green)])
        #expect(unique == [work])
        #expect(SnippetTag.proposed(name: "  ", among: [work]) == nil)
        #expect(SnippetTag.proposed(name: "work", among: [work]) == work)

        var used: [SnippetTag] = []
        for index in 0..<8 {
            let tag = SnippetTag.proposed(name: "Tag \(index)", among: used)
            #expect(tag != nil)
            if let tag { used.append(tag) }
        }
        #expect(Set(used.prefix(7).map(\.color)).count == 7)
    }

    @Test func tagFilterMatchesAnySelectedTagAndPrunesMissingTags() {
        let work = SnippetTag(name: "Work", color: .blue)
        let personal = SnippetTag(name: "Personal", color: .green)
        var filter = SnippetTag.Filter()
        #expect(filter.matches([]))
        filter.toggle(work.id)
        #expect(filter.matches([work]))
        #expect(!filter.matches([personal]))
        #expect(filter.matches([work, personal]))
        filter.toggle(personal.id)
        #expect(filter.matches([personal]))
        filter.toggle(work.id)
        #expect(filter.selectedIDs == [personal.id])
        filter.retain([work])
        #expect(filter.selectedIDs.isEmpty)
        #expect(filter.matches([]))
    }

    @Test func editorKeepsPendingTagsUntilSavedAndDraftsSuggestions() {
        let work = SnippetTag(name: "Work", color: .blue)
        let draft = SnippetEditorSession(record: nil)
        draft.focusedField = .tags
        draft.tagQuery = "Urgent"
        #expect(draft.tagSuggestions(in: [work]).map(\.name) == ["Urgent"])
        draft.commitTag(in: [work])
        #expect(draft.tags.map(\.name) == ["Urgent"])
        #expect(draft.tagQuery.isEmpty)
        draft.tagQuery = "Personal"
        draft.addTag(SnippetTag(name: "Personal", color: .green))
        draft.name = "Signed"
        draft.text = "Body"
        #expect(draft.snippet.tags.map(\.name) == ["Urgent", "Personal"])
        #expect(SnippetEditorSession(record: nil).snippet.tags.isEmpty)
    }

    @Test func raycastImportKeepsValidEntriesAndTheirSourceOrder() throws {
        let imported = RaycastSnippetImport.parse([
            ["title": "Email", "text": "person@example.com", "keyword": "  !email  "],
            ["title": "Multiline 雪", "text": "First\nSecond"],
            ["title": "Blank Keyword", "text": "Body", "keyword": "   "],
            ["title": "   ", "text": "Skipped"],
            ["title": "Missing Text"],
            ["name": "Retired Key", "text": "Skipped"]
        ])
        try #require(imported.count == 3)
        #expect(imported.map(\.name) == ["Email", "Multiline 雪", "Blank Keyword"])
        #expect(imported[1].text == "First\nSecond")
        #expect(imported[0].keyword == "!email")
        #expect(imported[2].keyword == nil)
        #expect(imported.allSatisfy { $0.isEnabled && !$0.showsConfirmation })
    }

    @Test func raycastImportRejectsUnrecognizedContainers() {
        #expect(RaycastSnippetImport.parse(["snippets": []]).isEmpty)
    }

    @Test func unnamedChoiceOnlyPromptClampsSelectionToItsBounds() {
        let field = SnippetTemplateEngine.MissingArgument(
            name: SnippetTemplateEngine.defaultArgumentName,
            options: ["personal@x.dev", "company@x.dev", "third@x.dev"])
        let prompt = SnippetArgumentsState(arguments: [field])
        #expect(prompt.values == [field.name: "personal@x.dev"])
        #expect(prompt.asksOnlyForChoices)
        #expect(!prompt.showsNames)
        #expect(prompt.focusedIndex == nil)

        prompt.moveChoice(at: 0, by: -1)
        #expect(prompt.choices == [0])
        prompt.moveChoice(at: 0, by: 1)
        #expect(prompt.values[field.name] == "company@x.dev")
        prompt.moveChoice(at: 0, by: 1)
        prompt.moveChoice(at: 0, by: 1)
        #expect(prompt.choices == [2])
    }

    @Test func namedChoicePromptKeepsDuplicateOptionsDistinctByPosition() {
        let prompt = SnippetArgumentsState(arguments: [
            .init(name: "Tone", options: ["same", "other", "same"])
        ])
        prompt.moveChoice(at: 0, by: 2)
        #expect(prompt.choices == [2])
        #expect(prompt.showsNames)
    }

    @Test func mixedArgumentFormReadsTextAndChoiceValuesAndWrapsFocus() {
        let prompt = SnippetArgumentsState(arguments: [
            .init(name: "Tone", options: ["happy", "sad"]),
            .init(name: "Recipient", options: []),
            .init(name: "Sign-off", options: ["Best", "Cheers"])
        ])
        prompt.texts[1] = "Sam"
        prompt.choices[2] = 1
        #expect(prompt.values == ["Tone": "happy", "Recipient": "Sam", "Sign-off": "Cheers"])
        #expect(!prompt.asksOnlyForChoices)
        prompt.moveChoice(at: 1, by: 1)
        #expect(prompt.choices == [0, 0, 1])

        prompt.moveFocus(backwards: false)
        #expect(prompt.focusedIndex == 0)
        for _ in 0..<3 { prompt.moveFocus(backwards: false) }
        #expect(prompt.focusedIndex == 0)
        prompt.moveFocus(backwards: true)
        #expect(prompt.focusedIndex == 2)
    }

    @Test func untouchedFreeTextArgumentExpandsToAnEmptyValue() {
        let prompt = SnippetArgumentsState(arguments: [.init(name: "Recipient", options: [])])
        #expect(prompt.values == ["Recipient": ""])
    }

    static func record(
        _ path: String, _ text: String, name: String = "Subject", keyword: String? = nil,
        enabled: Bool = true, showsConfirmation: Bool = false, pinned: Bool = false
    ) -> StoredSnippet {
        let snippet = Snippet(
            name: name, text: text, keyword: keyword, isEnabled: enabled,
            showsConfirmation: showsConfirmation,
            isPinned: pinned)
        return StoredSnippet(
            fileURL: URL(filePath: path), snippet: snippet,
            sourceRevision: .init(content: SnippetMarkdownSerializer.serialize(snippet)))
    }
}
