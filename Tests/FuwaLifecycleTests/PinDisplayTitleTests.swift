import AppKit
import FuwaCore
import Testing
@testable import Fuwa

@MainActor
@Suite(.serialized)
struct PinDisplayTitleTests {
    private func pin(_ id: CGWindowID, title: String = "Report.md",
                     bundle: String? = "example.editor", state: PinState = .live) -> PinSnapshot {
        PinSnapshot(id: UUID(), sourceWindowID: id, applicationName: "Editor", bundleIdentifier: bundle,
                    windowTitle: title, state: state, errorMessage: nil)
    }

    @Test func menuNumbersSameTitleFromOldestWithoutChangingTheTarget() throws {
        _ = NSApplication.shared
        let first = pin(32, state: .frozen(.sourceClosed))
        let second = pin(12)
        let model = AppModel()
        let controller = StatusBarController(model: model, statusItem: nil)
        defer { controller.invalidate() }
        model.updatePins([second, first])
        let rows = controller.makeMenu().items.filter { $0.submenu != nil }
        try #require(rows.count == 2)
        #expect(rows.map(\.title) == ["Editor — Report.md · 2", "Editor — Report.md · 1"])
        for (row, pin) in zip(rows, [second, first]) {
            #expect(row.toolTip == row.title)
            let unpin = try #require(row.submenu?.items.first { $0.identifier?.rawValue == "unpin" })
            #expect(unpin.representedObject as? UUID == pin.id)
        }
        #expect(model.pins == [second, first])
        model.updatePins([second])
        #expect(controller.makeMenu().items.first { $0.submenu != nil }?.title == "Editor — Report.md")
    }

    @Test func onlyMatchingWindowTitlesInTheSameApplicationShareAnOrdinal() {
        let first = pin(5)
        let second = pin(4, state: .frozen(.manual))
        let third = pin(1)
        let other = pin(2, bundle: "example.other")
        let notes = pin(3, title: "Notes.md")
        var region = pin(6)
        region.isRegionPin = true
        let pins = [third, other, notes, second, first, region]
        #expect(pins.map { $0.displayTitle(in: pins) } ==
            ["Report.md · 3", "Report.md", "Notes.md", "Report.md · 2", "Report.md · 1", "Report.md"])
        let untitled = [pin(7, title: "", bundle: nil), pin(8, title: "", bundle: nil)]
        #expect(untitled.map { $0.displayTitle(in: untitled) } == ["Editor · 2", "Editor · 1"])
    }

    @Test func shortenedMenuTitlesKeepOrdinalsAndExposeTheFullTitle() throws {
        _ = NSApplication.shared
        let title = String(repeating: "报告", count: 40) + ".md"
        let model = AppModel()
        model.updatePins([pin(2, title: title), pin(1, title: title)])
        let controller = StatusBarController(model: model, statusItem: nil)
        defer { controller.invalidate() }
        let rows = controller.makeMenu().items.filter { $0.submenu != nil }
        try #require(rows.count == 2)
        for (row, ordinal) in zip(rows, [2, 1]) {
            #expect(row.title.contains("…") && row.title.hasSuffix(" · \(ordinal)"))
            #expect(row.toolTip == "Editor — \(title) · \(ordinal)")
            #expect(row.accessibilityLabel() == row.toolTip)
        }
    }
}
