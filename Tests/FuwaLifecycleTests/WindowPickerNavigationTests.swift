import AppKit
import FuwaCore
import SwiftUI
import Testing
@testable import Fuwa

@MainActor
struct WindowPickerNavigationTests {
    private func choices() throws -> [FuwaWindowChoice] {
        let display = CGRect(x: 0, y: 0, width: 1280, height: 800)
        let space = try DisplayCoordinateSpace(primaryDisplayBounds: display, activeDisplayBounds: [display])
        return ["Résumé", "Brief", "Notes", "Sketch"].enumerated().map { index, title in
            let descriptor = WindowDescriptor(id: CGWindowID(index + 1), ownerPID: 42, bounds: display)
            return FuwaWindowChoice(title: title, applicationName: index < 2 ? "Preview" : "Editor",
                                    bundleIdentifier: nil, intent: .init(descriptor: descriptor, coordinateSpace: space))
        }
    }

    @Test func navigationSkipsPinnedRowsAndStopsAtTheEnds() throws {
        let windows = try choices()
        let first = WindowPickerResults(rows: windows, pinned: [1, 3], preferred: nil)
        #expect(first.rows.map(\.id) == [1, 2, 3, 4])
        #expect(first.selectedID == 2)
        #expect(first.moving(down: false) == 2)
        let last = WindowPickerResults(rows: windows, pinned: [1, 3], preferred: first.moving(down: true))
        #expect(last.selectedID == 4)
        #expect(last.moving(down: true) == 4)
        #expect(last.moving(down: false) == 2)
    }

    @Test func searchAndRefreshNeverSubmitAnUnavailableRow() throws {
        let windows = try choices()
        var search = WindowPickerSearch()
        search.choices = windows
        search.query = "  PREVIEW "
        let filtered = WindowPickerResults(rows: search.rows, pinned: [1], preferred: 4)
        #expect(filtered.rows.map(\.id) == [1, 2])
        #expect(filtered.selectedID == 2)
        search.query = "resume"
        let title = WindowPickerResults(rows: search.rows, pinned: [], preferred: nil)
        #expect(title.selectedID == 1)
        search.choices = Array(windows.dropFirst())
        #expect(search.rows.isEmpty)
        search.choices = windows.reversed()
        #expect(search.rows.map(\.id) == [1])
        search.query = ""
        let refreshed = WindowPickerResults(rows: search.rows, pinned: [], preferred: 2)
        #expect(refreshed.rows.map(\.id) == [4, 3, 2, 1])
        #expect(refreshed.selectedID == 2)
        for query in ["No results", "Brief", ""] {
            search.query = query
            let unavailable = WindowPickerResults(rows: search.rows, pinned: [1, 2, 3, 4], preferred: 2)
            #expect(unavailable.selectedID == nil)
            #expect(unavailable.moving(down: true) == nil)
        }
        search.choices = []
        let loading = WindowPickerResults(rows: search.rows, pinned: [], preferred: 4)
        #expect(loading.selectedID == nil)
    }

    @Test func editorCommandsRespectInputMethodComposition() {
        _ = NSApplication.shared
        var commands: [String] = []
        let delegate = WindowSearchField(prompt: "", hint: "", text: .constant(""),
            move: { commands.append($0 ? "down" : "up") }, submit: { commands.append("pin") },
            cancel: { commands.append("cancel") }).makeCoordinator()
        let control = NSSearchField()
        let editor = NSTextView()
        let selectors = [#selector(NSResponder.moveDown(_:)), #selector(NSResponder.moveUp(_:)),
                         #selector(NSResponder.insertNewline(_:)), #selector(NSResponder.cancelOperation(_:))]
        editor.setMarkedText("窗", selectedRange: NSRange(location: 0, length: 1),
                             replacementRange: NSRange(location: NSNotFound, length: 0))
        #expect(editor.hasMarkedText())
        for selector in selectors {
            #expect(!delegate.control(control, textView: editor, doCommandBy: selector))
        }
        #expect(commands.isEmpty)
        editor.unmarkText()
        for selector in selectors {
            #expect(delegate.control(control, textView: editor, doCommandBy: selector))
        }
        #expect(commands == ["down", "up", "pin", "cancel"])
        #expect(!delegate.control(control, textView: editor, doCommandBy: #selector(NSResponder.moveLeft(_:))))
    }
}
