import AppKit
import FuwaCore
import Testing
@testable import Fuwa

/// Exercise the real SwiftUI host without calling present(), changing the
/// activation policy, or ordering a window onto the user's desktop.
@Suite(.serialized)
@MainActor
struct ManagementPaletteTests {
    private func pins(_ count: Int) -> [PinSnapshot] {
        (0..<count).map { index in
            PinSnapshot(id: UUID(), sourceWindowID: CGWindowID(100 + index),
                        applicationName: "Preview", bundleIdentifier: "com.apple.Preview",
                        windowTitle: "Reference \(index + 1)", state: .live, errorMessage: nil)
        }
    }

    private func withPalette(_ check: @MainActor (AppModel, NSWindow, CGRect) async throws -> Void) async throws {
        // SwiftPM's test host has no app resources. Exercise the packaged
        // launcher's artwork without asking the Dock for the helper's icon.
        let app = NSApplication.shared
        let portrait = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Resources/FuwaPortrait.png")
        let image: NSImage? = NSImage(contentsOf: portrait)
        let portraitImage = try #require(image)
        app.applicationIconImage = portraitImage
        defer { app.applicationIconImage = nil }
        let model = AppModel(languagePreference: .english, screenRecordingPermission: .granted)
        let controller = MainWindowController(model: model)
        let window = controller.window
        defer {
            #expect(!window.isVisible && !window.isKeyWindow && !window.isMainWindow)
            controller.window.close()
        }
        let screen = try #require(window.screen ?? NSScreen.main)
        try await check(model, window, screen.visibleFrame)
    }

    /// Let AppKit apply the hosting controller's deferred size constraints.
    /// Reading only the frame immediately after a Combine event misses these.
    private func layout(_ window: NSWindow) async {
        // The model delivers the route and item count on the next main queue turn.
        await withCheckedContinuation { done in
            DispatchQueue.main.async { done.resume() }
        }
        window.contentView?.layoutSubtreeIfNeeded()
        #expect(!window.isVisible && !window.isKeyWindow)
    }

    private func expectHeight(_ height: CGFloat, of window: NSWindow, in screen: CGRect) {
        let expected = min(height, screen.height - 20)
        #expect(abs(window.frame.height - expected) <= 1)
        #expect(window.frame.minY >= screen.minY - 1)
        #expect(window.frame.maxY <= screen.maxY + 1)
    }

    @Test func automaticHeightFollowsCountAndResumesAfterSettings() async throws {
        try await withPalette { model, window, screen in
            let snapshots = pins(8)
            await layout(window)
            #expect(window.frame.width == 536)
            #expect(window.contentMinSize == CGSize(width: 436, height: 200))
            #expect(window.contentMaxSize.width == 1000)
            expectHeight(342, of: window, in: screen)
            for (count, height) in [(1, 210), (3, 362), (8, 742), (3, 362), (1, 210)] {
                model.updatePins(Array(snapshots.prefix(count)))
                await layout(window)
                expectHeight(CGFloat(height), of: window, in: screen)
            }
            model.showSettings()
            await layout(window)
            #expect(window.contentMinSize == CGSize(width: 436, height: 200))
            #expect(window.contentMaxSize.width == 1000)
            expectHeight(540, of: window, in: screen)
            model.updatePins(snapshots)
            await layout(window)
            expectHeight(540, of: window, in: screen)
            model.showPins()
            await layout(window)
            expectHeight(742, of: window, in: screen)
            model.updatePins([])
            await layout(window)
            expectHeight(342, of: window, in: screen)
        }
    }

    @Test func hiddenAndWrappedStatusDoesNotExpandManuallySizedPalette() async throws {
        try await withPalette { model, window, screen in
            let snapshots = pins(3)
            model.updatePins(snapshots)
            await layout(window)
            let height = min(540, screen.height - 20)
            window.setFrame(CGRect(x: screen.minX, y: screen.maxY - height, width: 436, height: height),
                            display: false)
            await layout(window)
            let chosen = window.frame
            #expect(chosen.width == 436)
            expectHeight(540, of: window, in: screen)
            let longRows = snapshots.map { pin in
                var row = PinSnapshot(id: pin.id, sourceWindowID: pin.sourceWindowID,
                    applicationName: "Preview with a long application name that wraps onto several lines",
                    bundleIdentifier: nil, windowTitle: "Reference document",
                    state: .frozen(.captureInterrupted),
                    errorMessage: String(repeating: "Capture was interrupted. Check the source window.\n", count: 5))
                row.options.presentationMode = .reference
                row.options.isLocked = true
                row.isHidden = true
                return row
            }
            for language in FuwaLanguagePreference.allCases {
                model.setLanguage(language)
                model.updatePins(longRows)
                model.updatePinsVisibility(true)
                await layout(window)
                #expect(window.frame == chosen, "Hidden rows in \(language) changed the user’s frame")
                model.updatePinsVisibility(false)
                model.updatePins(snapshots)
                await layout(window)
                #expect(window.frame == chosen, "Restoring rows in \(language) changed the user’s frame")
            }
            model.showSettings()
            await layout(window)
            #expect(window.frame == chosen)
            model.showPins()
            await layout(window)
            #expect(window.frame == chosen)
        }
    }

    @Test func manualManagerSizeSurvivesCountChangesAndOtherRoutes() async throws {
        try await withPalette { model, window, screen in
            model.updatePins(pins(1))
            await layout(window)
            let width = min(screen.width, 680)
            let height = min(screen.height - 20, 410)
            let chosen = CGRect(x: screen.maxX - width, y: screen.maxY - height,
                                width: width, height: height)
            window.setFrame(chosen, display: false)
            model.updatePins(pins(8))
            await layout(window)
            #expect(window.frame == chosen)
            model.showSettings()
            await layout(window)
            expectHeight(540, of: window, in: screen)
            #expect(window.frame.width == width)
            // Resizing Settings must not replace the manager's preferred height.
            window.setContentSize(CGSize(width: width, height: 320))
            model.showGuide()
            await layout(window)
            expectHeight(540, of: window, in: screen)
            model.showPins()
            await layout(window)
            #expect(window.frame == chosen)
        }
    }

    @Test func manualLowerEdgePlacementAfterSettings() async throws {
        try await withPalette { model, window, screen in
            model.updatePins(pins(1))
            await layout(window)
            let chosen = CGRect(x: screen.minX, y: screen.minY, width: 436, height: 300)
            window.setFrame(chosen, display: false)
            await layout(window)
            model.showSettings()
            await layout(window)
            expectHeight(540, of: window, in: screen)
            model.showPins()
            await layout(window)
            #expect(window.frame == chosen)
        }
    }

    @Test func movingSettingsTransfersTheNewPositionOnReturn() async throws {
        try await withPalette { model, window, screen in
            model.updatePins(pins(1))
            await layout(window)
            window.setFrameOrigin(screen.origin)
            model.showSettings()
            await layout(window)
            let upperRight = CGPoint(x: screen.maxX - window.frame.width, y: screen.maxY)
            window.setFrameTopLeftPoint(upperRight)
            await layout(window)
            model.showGuide()
            await layout(window)
            model.showPins()
            await layout(window)
            expectHeight(210, of: window, in: screen)
            #expect(abs(window.frame.minX - upperRight.x) <= 1)
            #expect(abs(window.frame.maxY - upperRight.y) <= 1)
        }
    }

    @Test func resizingFromEveryCornerAndEdgePreservesHorizontalPositionAndVisibleTop() async throws {
        try await withPalette { model, window, _ in
            let snapshots = pins(8)
            let one = Array(snapshots.prefix(1))
            model.updatePins(one)
            await layout(window)
            for display in NSScreen.screens {
                let screen = display.visibleFrame
                // A width-only resize must leave automatic height enabled.
                let width = min(1000, screen.width)
                let shortHeight = min(210, screen.height - 20)
                let tallHeight = min(742, screen.height - 20)
                for x in [screen.minX, screen.midX - width / 2, screen.maxX - width] {
                    for y in [screen.minY, screen.midY - shortHeight / 2, screen.maxY - shortHeight] {
                        window.setFrame(CGRect(x: x, y: y, width: width, height: shortHeight), display: false)
                        let before = window.frame
                        model.updatePins(snapshots)
                        await layout(window)
                        expectHeight(742, of: window, in: screen)
                        #expect(abs(window.frame.minX - x) <= 1)
                        #expect(window.frame.width == width)
                        let top = max(before.maxY, screen.minY + tallHeight)
                        #expect(abs(window.frame.maxY - top) <= 1)
                        model.updatePins(one)
                        await layout(window)
                        expectHeight(210, of: window, in: screen)
                        #expect(abs(window.frame.minX - x) <= 1)
                        #expect(abs(window.frame.maxY - top) <= 1)
                    }
                }
            }
        }
    }
}
