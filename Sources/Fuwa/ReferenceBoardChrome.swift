import AppKit
import FuwaCore

@MainActor
final class ReferenceBoardChromeController {
    var onResizeBegan: ((UUID) -> Void)?
    var onResizeGutter: ((UUID, ReferenceBoardSplitPath, CGPoint) -> Void)?
    var onResizeIntersection: ((UUID, ReferenceBoardIntersection, CGPoint) -> Void)?
    var onEqualizeGutter: ((UUID, ReferenceBoardSplitPath) -> Void)?
    var onEqualizeIntersection: ((UUID, ReferenceBoardIntersection) -> Void)?
    var onResizeEnded: ((UUID) -> Void)?

    private var previewPanel: NSPanel?
    private var previewView: ReferenceBoardPreviewView?
    private var overlays: [UUID: ReferenceBoardGutterPanel] = [:]

    func showPreview(frames: [CGRect], reduceMotion: Bool) {
        let usable = frames.filter(ReferenceBoardGeometry.isUsable)
        guard let union = ReferenceBoardGeometry.union(usable) else {
            hidePreview()
            return
        }
        let padded = union.insetBy(dx: -8, dy: -8)
        let panel = previewPanel ?? makePreviewPanel()
        previewPanel = panel
        panel.animationBehavior = .none
        panel.setFrame(padded, display: true)
        previewView?.frames = usable.map { frame in
            CGRect(x: frame.minX - padded.minX, y: frame.minY - padded.minY, width: frame.width, height: frame.height)
        }
        previewView?.unionFrame = CGRect(
            x: union.minX - padded.minX,
            y: union.minY - padded.minY,
            width: union.width,
            height: union.height
        )
        panel.orderFrontRegardless()
        if reduceMotion {
            panel.alphaValue = 1
        } else if panel.alphaValue < 1 {
            panel.alphaValue = 0
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.1
                context.timingFunction = CAMediaTimingFunction(name: .easeOut)
                panel.animator().alphaValue = 1
            }
        }
    }

    func hidePreview() {
        previewPanel?.orderOut(nil)
        previewPanel?.alphaValue = 1
    }

    func sync(boards: [ReferenceBoard], visible: Bool, level: NSWindow.Level) {
        let ids = Set(boards.map(\.id))
        for (id, panel) in overlays where !ids.contains(id) {
            panel.orderOut(nil)
            overlays[id] = nil
        }
        guard visible else {
            overlays.values.forEach { $0.orderOut(nil) }
            hidePreview()
            return
        }
        for board in boards {
            let panel = overlays[board.id] ?? makeGutterPanel(boardID: board.id)
            overlays[board.id] = panel
            panel.level = level
            panel.apply(board)
            panel.orderFrontRegardless()
        }
    }

    func hideAll() {
        hidePreview()
        overlays.values.forEach { $0.orderOut(nil) }
    }

    func removeAll() {
        hideAll()
        previewPanel = nil
        previewView = nil
        overlays.removeAll()
    }

    private func makePreviewPanel() -> NSPanel {
        let view = ReferenceBoardPreviewView(frame: .zero)
        previewView = view
        let panel = NSPanel(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        configureChrome(panel)
        panel.ignoresMouseEvents = true
        panel.contentView = view
        panel.level = NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 1)
        panel.animationBehavior = .none
        return panel
    }

    private func makeGutterPanel(boardID: UUID) -> ReferenceBoardGutterPanel {
        let panel = ReferenceBoardGutterPanel(boardID: boardID)
        panel.onResizeBegan = { [weak self] id in self?.onResizeBegan?(id) }
        panel.onResizeGutter = { [weak self] id, path, point in self?.onResizeGutter?(id, path, point) }
        panel.onResizeIntersection = { [weak self] id, intersection, point in
            self?.onResizeIntersection?(id, intersection, point)
        }
        panel.onEqualizeGutter = { [weak self] id, path in self?.onEqualizeGutter?(id, path) }
        panel.onEqualizeIntersection = { [weak self] id, intersection in
            self?.onEqualizeIntersection?(id, intersection)
        }
        panel.onResizeEnded = { [weak self] id in self?.onResizeEnded?(id) }
        return panel
    }

    private func configureChrome(_ panel: NSPanel) {
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllApplications, .fullScreenAuxiliary, .stationary, .ignoresCycle, .canJoinAllSpaces]
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.sharingType = .none
        panel.animationBehavior = .none
    }
}

@MainActor
private final class ReferenceBoardPreviewView: NSView {
    var frames: [CGRect] = [] {
        didSet { needsDisplay = true }
    }
    var unionFrame: CGRect = .zero {
        didSet { needsDisplay = true }
    }

    override var isOpaque: Bool { false }

    override func draw(_ dirtyRect: NSRect) {
        let lavender = NSColor(calibratedRed: 0.384, green: 0.267, blue: 0.710, alpha: 1)
        if ReferenceBoardGeometry.isUsable(unionFrame) {
            let boardPath = NSBezierPath(roundedRect: unionFrame.insetBy(dx: 0.5, dy: 0.5), xRadius: 14, yRadius: 14)
            lavender.withAlphaComponent(0.06).setFill()
            boardPath.fill()
            lavender.withAlphaComponent(0.28).setStroke()
            boardPath.lineWidth = 1
            boardPath.stroke()
        }
        for frame in frames {
            let path = NSBezierPath(roundedRect: frame.insetBy(dx: 1.5, dy: 1.5), xRadius: 12, yRadius: 12)
            lavender.withAlphaComponent(0.10).setFill()
            path.fill()
            lavender.withAlphaComponent(0.92).setStroke()
            path.lineWidth = 1.5
            path.stroke()
        }
    }
}

@MainActor
private final class ReferenceBoardGutterPanel: NSPanel {
    let boardID: UUID
    var onResizeBegan: ((UUID) -> Void)?
    var onResizeGutter: ((UUID, ReferenceBoardSplitPath, CGPoint) -> Void)?
    var onResizeIntersection: ((UUID, ReferenceBoardIntersection, CGPoint) -> Void)?
    var onEqualizeGutter: ((UUID, ReferenceBoardSplitPath) -> Void)?
    var onEqualizeIntersection: ((UUID, ReferenceBoardIntersection) -> Void)?
    var onResizeEnded: ((UUID) -> Void)?
    private let gutterView = ReferenceBoardGutterView(frame: .zero)

    init(boardID: UUID) {
        self.boardID = boardID
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        level = .floating
        collectionBehavior = [.canJoinAllApplications, .fullScreenAuxiliary, .stationary, .ignoresCycle, .canJoinAllSpaces]
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        sharingType = .none
        ignoresMouseEvents = false
        acceptsMouseMovedEvents = true
        animationBehavior = .none
        contentView = gutterView
        gutterView.onResizeBegan = { [weak self] in
            guard let self else { return }
            self.onResizeBegan?(self.boardID)
        }
        gutterView.onResizeGutter = { [weak self] path, point in
            guard let self else { return }
            self.onResizeGutter?(self.boardID, path, point)
        }
        gutterView.onResizeIntersection = { [weak self] intersection, point in
            guard let self else { return }
            self.onResizeIntersection?(self.boardID, intersection, point)
        }
        gutterView.onEqualizeGutter = { [weak self] path in
            guard let self else { return }
            self.onEqualizeGutter?(self.boardID, path)
        }
        gutterView.onEqualizeIntersection = { [weak self] intersection in
            guard let self else { return }
            self.onEqualizeIntersection?(self.boardID, intersection)
        }
        gutterView.onResizeEnded = { [weak self] in
            guard let self else { return }
            self.onResizeEnded?(self.boardID)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    func apply(_ board: ReferenceBoard) {
        setFrame(board.bounds, display: true)
        gutterView.board = board
    }
}

@MainActor
private final class ReferenceBoardGutterView: NSView {
    var board: ReferenceBoard? {
        didSet {
            window?.invalidateCursorRects(for: self)
            needsDisplay = true
        }
    }
    var onResizeBegan: (() -> Void)?
    var onResizeGutter: ((ReferenceBoardSplitPath, CGPoint) -> Void)?
    var onResizeIntersection: ((ReferenceBoardIntersection, CGPoint) -> Void)?
    var onEqualizeGutter: ((ReferenceBoardSplitPath) -> Void)?
    var onEqualizeIntersection: ((ReferenceBoardIntersection) -> Void)?
    var onResizeEnded: (() -> Void)?

    private var activeGutter: ReferenceBoardSplitPath?
    private var activeIntersection: ReferenceBoardIntersection?
    private var hoveredHit: ReferenceBoardPointerHit?
    private var trackingArea: NSTrackingArea?

    override var isOpaque: Bool { false }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea { removeTrackingArea(trackingArea) }
        let area = NSTrackingArea(
            rect: .zero,
            options: [.mouseEnteredAndExited, .mouseMoved, .activeAlways, .inVisibleRect],
            owner: self
        )
        addTrackingArea(area)
        trackingArea = area
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        let local = convert(point, from: superview)
        return interactiveHit(at: local) ? self : nil
    }

    override func resetCursorRects() {
        guard let board else { return }
        for gutter in ReferenceBoardResize.gutters(for: board) {
            addCursorRect(
                convertFromBoard(ReferenceBoardResize.expandedHitRect(for: gutter)),
                cursor: gutter.axis == .horizontal ? .resizeLeftRight : .resizeUpDown
            )
        }
        for intersection in ReferenceBoardResize.intersections(for: board) {
            addCursorRect(convertFromBoard(intersection.rect), cursor: .crosshair)
        }
    }

    override func mouseMoved(with event: NSEvent) {
        updateHover(at: convert(event.locationInWindow, from: nil))
    }

    override func mouseEntered(with event: NSEvent) {
        updateHover(at: convert(event.locationInWindow, from: nil))
    }

    override func mouseExited(with event: NSEvent) {
        hoveredHit = nil
        needsDisplay = true
    }

    override func mouseDown(with event: NSEvent) {
        guard let board else { return }
        let local = convert(event.locationInWindow, from: nil)
        let boardPoint = convertToBoard(local)
        if event.clickCount == 2, let intersection = ReferenceBoardResize.hitIntersection(at: boardPoint, board: board) {
            onEqualizeIntersection?(intersection)
            return
        }
        if event.clickCount == 2, let gutter = ReferenceBoardResize.hitGutter(at: boardPoint, board: board) {
            onEqualizeGutter?(gutter.path)
            return
        }
        if let intersection = ReferenceBoardResize.hitIntersection(at: boardPoint, board: board) {
            activeIntersection = intersection
            onResizeBegan?()
            return
        }
        if let gutter = ReferenceBoardResize.hitGutter(at: boardPoint, board: board) {
            activeGutter = gutter.path
            onResizeBegan?()
        }
    }

    override func mouseDragged(with event: NSEvent) {
        let screen = NSEvent.mouseLocation
        if let activeIntersection {
            onResizeIntersection?(activeIntersection, screen)
        } else if let activeGutter {
            onResizeGutter?(activeGutter, screen)
        }
    }

    override func mouseUp(with event: NSEvent) {
        if activeGutter != nil || activeIntersection != nil {
            onResizeEnded?()
        }
        activeGutter = nil
        activeIntersection = nil
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let board else { return }
        let lavender = NSColor(calibratedRed: 0.384, green: 0.267, blue: 0.710, alpha: 1)
        for gutter in ReferenceBoardResize.gutters(for: board) {
            let rect = convertFromBoard(gutter.rect)
            let hovered = isHovering(gutter: gutter)
            lavender.withAlphaComponent(hovered ? 0.34 : 0.16).setFill()
            rect.fill()
        }
        if case .intersection(let intersection) = hoveredHit {
            let rect = convertFromBoard(intersection.rect).insetBy(dx: 6, dy: 6)
            lavender.withAlphaComponent(0.55).setFill()
            NSBezierPath(ovalIn: rect).fill()
        }
    }

    private func updateHover(at local: NSPoint) {
        guard let board else { return }
        let next = ReferenceBoardResize.hit(at: convertToBoard(local), board: board)
        if next != hoveredHit {
            hoveredHit = next
            needsDisplay = true
        }
    }

    private func isHovering(gutter: ReferenceBoardGutter) -> Bool {
        switch hoveredHit {
        case .gutter(let hovered):
            return hovered.path == gutter.path
        case .intersection(let intersection):
            return intersection.horizontalPath == gutter.path || intersection.verticalPath == gutter.path
        case nil:
            return false
        }
    }

    private func interactiveHit(at local: NSPoint) -> Bool {
        guard let board else { return false }
        return ReferenceBoardResize.hit(at: convertToBoard(local), board: board) != nil
    }

    private func convertToBoard(_ local: NSPoint) -> CGPoint {
        guard let board else { return local }
        return CGPoint(x: board.bounds.minX + local.x, y: board.bounds.minY + local.y)
    }

    private func convertFromBoard(_ rect: CGRect) -> CGRect {
        guard let board else { return rect }
        return CGRect(
            x: rect.minX - board.bounds.minX,
            y: rect.minY - board.bounds.minY,
            width: rect.width,
            height: rect.height
        )
    }
}
