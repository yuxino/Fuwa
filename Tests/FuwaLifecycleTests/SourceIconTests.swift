import AppKit
import Testing
@testable import Fuwa

@MainActor
struct SourceIconTests {
    @Test func rowsShareOnlyTheMatchingSource() {
        let preview = SourceIcon.cached(bundleIdentifier: "fixture.preview", name: "Preview")
        #expect(preview === SourceIcon.cached(bundleIdentifier: "fixture.preview", name: "Aperçu"))
        #expect(preview !== SourceIcon.cached(bundleIdentifier: "fixture.editor", name: "Preview"))
        #expect(preview !== SourceIcon.cached(bundleIdentifier: nil, name: "Preview"))
    }

    @Test func waitingForIconServicesDoesNotBlockTheMainActor() async throws {
        // Use a private queue so an actual system-service outage can't stall
        // the simulated lookup behind it.
        let queue = DispatchQueue(label: "fixture.icons")
        let gate = DispatchSemaphore(value: 0)
        let (calls, reporter) = AsyncStream<Bool>.makeStream()
        let portrait = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Resources/FuwaPortrait.png")
        let png = try Data(contentsOf: portrait)
        let source = SourceIcon {
            reporter.yield(Thread.isMainThread)
            guard gate.wait(timeout: .now() + 5) == .success else { return nil }
            return png
        }
        source.start(on: queue)
        source.start(on: queue)
        var events = calls.makeAsyncIterator()
        let onMainThread = await events.next()
        #expect(onMainThread == false)
        #expect(source.image == nil)
        gate.signal()
        await withCheckedContinuation { done in
            queue.async {
                reporter.finish()
                DispatchQueue.main.async { done.resume() }
            }
        }
        let second = await events.next()
        #expect(second == nil)
        #expect(source.image != nil)
    }
}
