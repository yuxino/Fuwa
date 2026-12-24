import AppKit
import Combine
import SwiftUI

/// A persistent management surface opened from the menu bar or the Dock.
/// The menu and window share live pin, navigation and permission state.
@MainActor
final class MainWindowController: NSObject {
    let window: NSWindow
    private let model: AppModel
    private var layoutSubscription: AnyCancellable?
    private var lastAutomaticHeight: CGFloat?
    private var preferredManagerHeight: CGFloat?
    private var wasManaging = false
    private var managerTop: CGFloat?
    private var auxiliaryFrame: CGRect?

    init(model: AppModel) {
        self.model = model
        window = NSWindow(
            contentRect: NSRect(origin: .zero, size: Self.defaultContentSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(applicationDidBecomeActive),
            name: NSApplication.didBecomeActiveNotification, object: NSApp)
        NotificationCenter.default.addObserver(self, selector: #selector(applicationDidResignActive),
            name: NSApplication.didResignActiveNotification, object: NSApp)

        window.title = model.copy.text(.appName)
        window.appearance = NSAppearance(named: .aqua)
        window.backgroundColor = .white
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isReleasedWhenClosed = false
        window.isRestorable = false
        // SwiftUI's implicit minimum can grow when hidden or wrapped status
        // labels change. Only navigation and item count drive automatic sizing.
        let host = NSHostingView(rootView: MainView(model: model))
        host.sizingOptions = []
        // An NSHostingView installed as the content view can overwrite
        // AppKit's size limits on its next layout even with sizingOptions empty.
        let wrapper = NSView(frame: NSRect(origin: .zero, size: Self.defaultContentSize))
        host.frame = wrapper.bounds
        host.autoresizingMask = [.width, .height]
        wrapper.addSubview(host)
        window.contentView = wrapper
        window.contentMinSize = Self.minimumContentSize
        window.contentMaxSize = NSSize(
            width: Self.maximumContentWidth,
            height: .greatestFiniteMagnitude
        )
        window.setContentSize(Self.defaultContentSize)
        layoutSubscription = model.$route.combineLatest(model.$pins.map(\.count).removeDuplicates())
            // @Published sends before the new value is installed. Resizing
            // synchronously would lay out the previous route for a frame.
            .receive(on: DispatchQueue.main)
            .sink { [weak self] route, count in self?.fit(route: route, count: count) }
        fit(route: model.route, count: model.pins.count)
        window.center()
    }

    private func fit(route: FuwaMainRoute, count: Int) {
        guard !window.styleMask.contains(.fullScreen), !window.inLiveResize else { return }
        let managing = route == .pins
        var frame = window.frame
        if wasManaging, let lastAutomaticHeight, abs(frame.height - lastAutomaticHeight) > 1 {
            preferredManagerHeight = frame.height
        }
        let natural = count == 0 ? Self.defaultContentSize.height : 134 + 76 * CGFloat(count)
        let target = managing ? (preferredManagerHeight ?? natural) : 540
        let visible = (window.screen ?? NSScreen.main)?.visibleFrame
        let height = min(target, (visible?.height ?? 840) - 20)
        var top = frame.maxY
        if !wasManaging, let auxiliaryFrame, auxiliaryFrame != frame { managerTop = nil }
        if wasManaging && !managing { managerTop = top }
        if !wasManaging && managing {
            if auxiliaryFrame == frame, let managerTop { top = managerTop }
            managerTop = nil
        }
        defer {
            wasManaging = managing
            lastAutomaticHeight = height
            auxiliaryFrame = managing ? nil : window.frame
        }
        guard abs(height - frame.height) > 1 || abs(top - frame.maxY) > 1 else { return }
        frame.origin.y = max(visible?.minY ?? 0, min(top, visible?.maxY ?? top) - height)
        frame.size.height = height
        window.setFrame(frame, display: window.isVisible)
    }

    /// Opens the window and brings Fuwa forward. Called when the Dock icon is
    /// clicked, including relaunches that macOS routes to the running copy.
    func present() {
        if !window.isVisible {
            window.center()
        }
        // Ordering alone cannot lift a normal window above floating mirrors.
        window.level = NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 1)
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        FuwaDockPresence.update(keepInDock: model.keepInDock)
    }

    @objc private func applicationDidBecomeActive() {
        guard window.isVisible else { return }
        window.level = NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 1)
    }

    @objc private func applicationDidResignActive() {
        // Management should not stay above other apps after the user leaves Fuwa.
        window.level = .normal
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // Allow a single-row palette or a taller list, with user resizing taking priority.
    private static let defaultContentSize = NSSize(width: 536, height: 342)
    private static let minimumContentSize = NSSize(width: 436, height: 200)
    private static let maximumContentWidth: CGFloat = 1000
}
