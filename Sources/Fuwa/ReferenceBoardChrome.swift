import AppKit
import FuwaCore

@MainActor
final class ReferenceBoardChromeController {
    var onResizeBegan: ((UUID) -> Void)?
    var onResizeGutter: ((UUID, ReferenceBoardSplitPath, CGPoint) -> Void)?
    var onResizeIntersection: ((UUID, ReferenceBoardIntersection, CGPoint) -> Void)?
    var onEqualizeGutter: ((UUID, ReferenceBoardSplitPath) -> Void)?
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
        let padded = union.insetBy(dx: -6, dy: -6)
        let panel = previewPanel ?? makePreviewPanel()
        previewPanel = panel
        panel.setFrame(padded, display: true)
        previewView?.frames = usable.map { frame in
            CGRect(x: frame.minX - padded.minX, y: frame.minY - padded.minY, width: frame.width, height: frame.height)
        }
        previewView?.reduceMotion = reduceMotion
        panel.orderFrontRegardless()
        if reduceMotion {
            panel.alphaValue = 1
        } else if panel.alphaValue < 1 {
            panel.alphaValue = 0
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.12
                panel.animator().alphaValue = 1
            }
        }
    }

    func hidePreview() {
        previewPanel?.orderOut(nil)
        previewPanel?.alphaValue = 1
    }

    func sync(boards: [ReferenceBoard], visible: Bool) {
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
    }
}

@MainActor
private final class ReferenceBoardPreviewView: NSView {
    var frames: [CGRect] = [] {
        didSet { needsDisplay = true }
    }
    var reduceMotion = false

    override var isOpaque: Bool { false }

    override func draw(_ dirtyRect: NSRect) {
        let lavender = NSColor(calibratedRed: 0.384, green: 0.267, blue: 0.710, alpha: 1)
        for frame in frames {
            let path = NSBezierPath(roundedRect: frame.insetBy(dx: 1, dy: 1), xRadius: 12, yRadius: 12)
            lavender.withAlphaComponent(0.12).setFill()
            path.fill()
            lavender.withAlphaComponent(0.88).setStroke()
            path.lineWidth = 2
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
    var onResizeEnded: ((UUID) -> Void)?
    private let gutterView = ReferenceBoardGutterView(frame: .zero)

    init(boardID: UUID) {
        self.boardID = boardID
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        level = NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 1)
        collectionBehavior = [.canJoinAllApplications, .fullScreenAuxiliary, .stationary, .ignoresCycle, .canJoinAllSpaces]
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        sharingType = .none
        ignoresMouseEvents = false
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
    var onResizeEnded: (() -> Void)?

    private var activeGutter: ReferenceBoardSplitPath?
    private var activeIntersection: ReferenceBoardIntersection?

    override var isOpaque: Bool { false }

    override func hitTest(_ point: NSPoint) -> NSView? {
        let local = convert(point, from: superview)
        return interactiveHit(at: local) ? self : nil
    }

    override func resetCursorRects() {
        guard let board else { return }
        for gutter in ReferenceBoardResize.gutters(for: board) {
            let rect = convertFromBoard(gutter.rect.insetBy(
                dx: gutter.axis == .horizontal ? -ReferenceBoardGeometry.gutterHitSlop : 0,
                dy: gutter.axis == .vertical ? -ReferenceBoardGeometry.gutterHitSlop : 0
            ))
            addCursorRect(rect, cursor: gutter.axis == .horizontal ? .resizeLeftRight : .resizeUpDown)
        }
        for intersection in ReferenceBoardResize.intersections(for: board) {
            addCursorRect(convertFromBoard(intersection.rect), cursor: .crosshair)
        }
    }

    override func mouseDown(with event: NSEvent) {
        guard let board else { return }
        let local = convert(event.locationInWindow, from: nil)
        let boardPoint = convertToBoard(local)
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

    private func interactiveHit(at local: NSPoint) -> Bool {
        guard let board else { return false }
        let boardPoint = convertToBoard(local)
        return ReferenceBoardResize.hitIntersection(at: boardPoint, board: board) != nil
            || ReferenceBoardResize.hitGutter(at: boardPoint, board: board) != nil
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
