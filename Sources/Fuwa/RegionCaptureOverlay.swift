import AppKit
import FuwaCore

/// Selects one display-local rectangle. Nothing is captured until Return.
@MainActor
final class RegionCaptureOverlayController {
    var isActive: Bool { !views.isEmpty }
    private var panels: [RegionCaptureOverlayPanel] = []
    private var views: [RegionCaptureOverlayView] = []
    private weak var selectedView: RegionCaptureOverlayView?
    private var onConfirm: ((RegionSelection) -> Void)?
    private var onCancel: (() -> Void)?

    func begin(
        copy: FuwaCopy,
        onConfirm: @escaping (RegionSelection) -> Void,
        onCancel: @escaping () -> Void
    ) {
        guard !isActive else { return }
        panels = NSScreen.screens.map {
            RegionCaptureOverlayPanel(screen: $0, instructions: copy.text(.regionOverlayInstructions))
        }
        begin(in: panels.map(\.overlayView), onConfirm: onConfirm, onCancel: onCancel)
        for panel in panels {
            panel.orderFrontRegardless()
        }
        panels.first?.makeKey()
    }

    func begin(
        in views: [RegionCaptureOverlayView],
        onConfirm: @escaping (RegionSelection) -> Void,
        onCancel: @escaping () -> Void
    ) {
        guard !isActive else { return }
        guard !views.isEmpty else { onCancel(); return }
        self.views = views
        self.onConfirm = onConfirm
        self.onCancel = onCancel
        for view in views { view.controller = self }
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenParametersChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    func dismiss() {
        guard isActive else { return }
        NotificationCenter.default.removeObserver(self)
        selectedView = nil
        for view in views {
            view.controller = nil
            view.clearSelection()
        }
        views.removeAll()
        for panel in panels { panel.orderOut(nil) }
        panels.removeAll()
        onConfirm = nil
        onCancel = nil
    }

    fileprivate func startSelection(in view: RegionCaptureOverlayView?) {
        selectedView?.clearSelection()
        selectedView = view
    }

    /// Carbon receives a configured global shortcut before the panel sees it.
    /// Only borrow a recorded ⌘A while this selector is actually on screen.
    func handleGlobalShortcut(_ shortcut: KeyboardShortcut?) -> Bool {
        guard isActive, let shortcut, shortcut.modifiers == .command,
              shortcut.keyLabel.lowercased() == "a" else { return false }
        selectDisplay(at: NSEvent.mouseLocation)
        return true
    }

    func selectDisplay(at pointer: CGPoint) {
        // In unflipped AppKit coordinates, the top and left edges belong to
        // this display. Do not substitute the main display for a gap.
        guard selectedView?.isDragging != true else { return }
        let target = views.first {
            $0.displayID != kCGNullDirectDisplay && NSMouseInRect(pointer, $0.screenFrame, false)
        }
        // An unresolved pointer must not leave an earlier display armed for Return.
        startSelection(in: target)
        target?.selectEntireDisplay()
    }

    func moveSelection(dx: CGFloat, dy: CGFloat) {
        selectedView?.moveSelection(dx: dx, dy: dy)
    }

    func confirmSelection() {
        guard selectedView?.isDragging != true else { return }
        guard let selection = selectedView?.selection else { cancelSelection(); return }
        let handler = onConfirm
        dismiss()
        handler?(selection)
    }

    func cancelSelection() {
        let handler = onCancel
        dismiss()
        handler?()
    }

    @objc private func screenParametersChanged() {
        cancelSelection()
    }
}

/// Borderless, non-activating panel above normal windows but below the
/// screen-saver level. It can become key to receive Return/Escape without
/// activating Fuwa or permanently stealing focus from the frontmost app.
@MainActor
final class RegionCaptureOverlayPanel: NSPanel {
    let overlayView: RegionCaptureOverlayView

    init(screen: NSScreen, instructions: String) {
        overlayView = RegionCaptureOverlayView(frame: CGRect(origin: .zero, size: screen.frame.size))
        // The `screen:` convenience initializer re-enters the inherited
        // MainActor-isolated designated init from ObjC and traps under Swift 6
        // dynamic isolation checks; contentRect is already in global coordinates.
        super.init(
            contentRect: screen.frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        overlayView.screenFrame = screen.frame
        overlayView.displayID = (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)
            .map { CGDirectDisplayID(truncating: $0) } ?? kCGNullDirectDisplay
        overlayView.instructions = instructions
        overlayView.setAccessibilityElement(true)
        overlayView.setAccessibilityRole(.group)
        overlayView.setAccessibilityLabel(instructions)
        contentView = overlayView
        initialFirstResponder = overlayView
        makeFirstResponder(overlayView)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        isFloatingPanel = true
        hidesOnDeactivate = false
        sharingType = .none
        level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.screenSaverWindow)) - 1)
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        isMovable = false
        animationBehavior = .none
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func cancelOperation(_ sender: Any?) {
        overlayView.controller?.cancelSelection()
    }
}

@MainActor
final class RegionCaptureOverlayView: NSView {
    weak var controller: RegionCaptureOverlayController?
    var screenFrame: CGRect = .zero
    var displayID: CGDirectDisplayID = 0
    var instructions: String = ""

    private var dragOrigin: CGPoint?
    private var localSelection: CGRect?
    private(set) var isDragging = false

    private static let brand = NSColor(red: 0.58, green: 0.44, blue: 0.86, alpha: 1)

    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override var isFlipped: Bool { false }

    override func resetCursorRects() {
        discardCursorRects()
        addCursorRect(bounds, cursor: .crosshair)
    }

    func clearSelection() {
        dragOrigin = nil
        localSelection = nil
        isDragging = false
        needsDisplay = true
    }

    override func mouseDown(with event: NSEvent) {
        window?.makeKey()
        controller?.startSelection(in: self)
        dragOrigin = convert(event.locationInWindow, from: nil)
        localSelection = nil
        isDragging = true
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        guard let origin = dragOrigin else { return }
        let point = convert(event.locationInWindow, from: nil)
        let rect = CGRect(
            x: min(origin.x, point.x),
            y: min(origin.y, point.y),
            width: abs(point.x - origin.x),
            height: abs(point.y - origin.y)
        ).intersection(bounds)
        localSelection = rect.isNull ? nil : rect
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        isDragging = false
        dragOrigin = nil
        guard selection != nil else {
            controller?.cancelSelection()
            return
        }
        needsDisplay = true
    }

    // Command shortcuts go through AppKit's equivalent lookup before keyDown.
    // These handlers exist only on the active overlay, never in a global monitor.
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if handleSelectAll(event) { return true }
        return super.performKeyEquivalent(with: event)
    }

    private func handleSelectAll(_ event: NSEvent) -> Bool {
        guard let controller, event.type == .keyDown,
              event.modifierFlags.intersection([.command, .option, .control, .shift]) == .command,
              event.charactersIgnoringModifiers?.lowercased() == "a"
                || event.characters?.lowercased() == "a" else { return false }
        if !event.isARepeat { controller.selectDisplay(at: NSEvent.mouseLocation) }
        return true
    }

    override func keyDown(with event: NSEvent) {
        if handleSelectAll(event) { return }
        if event.keyCode == 53 { controller?.cancelSelection(); return }
        guard event.modifierFlags.intersection([.command, .option, .control, .shift]).isEmpty else { return }
        switch event.keyCode {
        case 36, 76: controller?.confirmSelection()
        case 123: controller?.moveSelection(dx: -1, dy: 0)
        case 124: controller?.moveSelection(dx: 1, dy: 0)
        case 125: controller?.moveSelection(dx: 0, dy: -1)
        case 126: controller?.moveSelection(dx: 0, dy: 1)
        default: break
        }
    }

    var selection: RegionSelection? {
        guard displayID != kCGNullDirectDisplay, let rect = localSelection,
              rect.width >= RegionCaptureGeometry.minimumSide,
              rect.height >= RegionCaptureGeometry.minimumSide else { return nil }
        return RegionSelection(
            displayID: displayID,
            appKitRect: rect.offsetBy(dx: screenFrame.minX, dy: screenFrame.minY),
            displayAppKitBounds: screenFrame
        )
    }

    fileprivate func selectEntireDisplay() {
        localSelection = CGRect(origin: .zero, size: screenFrame.size)
        needsDisplay = true
    }

    fileprivate func moveSelection(dx: CGFloat, dy: CGFloat) {
        guard !isDragging, let rect = localSelection else { return }
        let x = min(max(rect.minX + dx, bounds.minX), bounds.maxX - rect.width)
        let y = min(max(rect.minY + dy, bounds.minY), bounds.maxY - rect.height)
        localSelection = CGRect(origin: CGPoint(x: x, y: y), size: rect.size)
        needsDisplay = true
    }

    override func draw(_ dirtyRect: CGRect) {
        NSColor.black.withAlphaComponent(0.12).setFill()
        bounds.fill()
        defer { drawInstructions() }
        guard let rect = localSelection else { return }
        Self.brand.withAlphaComponent(0.16).setFill()
        rect.fill()
        Self.brand.setStroke()
        let border = NSBezierPath(rect: rect.insetBy(dx: 0.5, dy: 0.5))
        border.lineWidth = 1
        border.stroke()
        drawSizeLabel(for: rect)
    }

    private func drawInstructions() {
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        style.lineBreakMode = .byWordWrapping
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 13, weight: .medium),
            .paragraphStyle: style,
            .foregroundColor: NSColor.white
        ]
        let text = instructions as NSString
        let width = min(ceil(text.size(withAttributes: attributes).width), max(1, bounds.width - 60))
        let options: NSString.DrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        let height = ceil(text.boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: options, attributes: attributes
        ).height)
        let pill = CGRect(
            x: bounds.midX - width / 2 - 14,
            y: bounds.maxY - height - 46,
            width: width + 28,
            height: height + 14
        )
        NSColor.black.withAlphaComponent(0.74).setFill()
        NSBezierPath(roundedRect: pill, xRadius: 14, yRadius: 14).fill()
        text.draw(with: pill.insetBy(dx: 14, dy: 7), options: options, attributes: attributes)
    }

    private func drawSizeLabel(for rect: CGRect) {
        let label = "\(Int(rect.width.rounded())) × \(Int(rect.height.rounded()))" as NSString
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .medium),
            .foregroundColor: NSColor.white
        ]
        let size = label.size(withAttributes: attributes)
        let pillSize = CGSize(width: size.width + 14, height: size.height + 8)
        var origin = CGPoint(x: rect.maxX - pillSize.width, y: rect.minY - pillSize.height - 6)
        if origin.y < bounds.minY + 4 { origin.y = min(rect.maxY + 6, bounds.maxY - pillSize.height - 4) }
        origin.x = min(max(origin.x, bounds.minX + 4), bounds.maxX - pillSize.width - 4)
        origin.y = min(max(origin.y, bounds.minY + 4), bounds.maxY - pillSize.height - 4)
        let pill = CGRect(origin: origin, size: pillSize)
        NSColor.black.withAlphaComponent(0.6).setFill()
        NSBezierPath(roundedRect: pill, xRadius: 5, yRadius: 5).fill()
        label.draw(at: CGPoint(x: pill.minX + 7, y: pill.minY + 4), withAttributes: attributes)
    }
}
