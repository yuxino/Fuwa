import CoreGraphics
import Foundation

public enum ReferenceBoardPointerHit: Equatable, Sendable {
    case gutter(ReferenceBoardGutter)
    case intersection(ReferenceBoardIntersection)
}

public enum ReferenceBoardResize {
    public static func gutters(for board: ReferenceBoard) -> [ReferenceBoardGutter] {
        let gutter = ReferenceBoardGeometry.sanitizedGutter(board.gutter, in: board.bounds)
        return ReferenceBoardLayout.splitBounds(for: board).map { split in
            let children = ReferenceBoardLayout.childBounds(
                axis: split.axis, ratio: split.ratio, bounds: split.bounds, gutter: gutter
            )
            return ReferenceBoardGutter(boardID: board.id, path: split.path, axis: split.axis, rect: children.gutter)
        }
    }

    public static func intersections(for board: ReferenceBoard) -> [ReferenceBoardIntersection] {
        let gutters = gutters(for: board)
        let columns = gutters.filter { $0.axis == .horizontal }
        let rows = gutters.filter { $0.axis == .vertical }
        var result: [ReferenceBoardIntersection] = []
        let size = ReferenceBoardGeometry.intersectionHitSize
        for column in columns {
            for row in rows {
                let expandedColumn = column.rect.insetBy(dx: -2, dy: -2)
                let expandedRow = row.rect.insetBy(dx: -2, dy: -2)
                let overlap = expandedColumn.intersection(expandedRow)
                guard !overlap.isNull, overlap.width > 0 || overlap.height > 0 else { continue }
                let center = CGPoint(x: column.rect.midX, y: row.rect.midY)
                result.append(
                    ReferenceBoardIntersection(
                        boardID: board.id,
                        horizontalPath: column.path,
                        verticalPath: row.path,
                        rect: CGRect(x: center.x - size / 2, y: center.y - size / 2, width: size, height: size)
                    )
                )
            }
        }
        return result
    }

    public static func hitGutter(at point: CGPoint, board: ReferenceBoard) -> ReferenceBoardGutter? {
        gutters(for: board)
            .compactMap { gutter -> (ReferenceBoardGutter, CGFloat)? in
                let hitRect = expandedHitRect(for: gutter)
                guard hitRect.contains(point) else { return nil }
                let centerDistance = hypot(point.x - gutter.rect.midX, point.y - gutter.rect.midY)
                return (gutter, centerDistance)
            }
            .min(by: { $0.1 < $1.1 })?
            .0
    }

    public static func hitIntersection(at point: CGPoint, board: ReferenceBoard) -> ReferenceBoardIntersection? {
        intersections(for: board)
            .filter { $0.rect.contains(point) }
            .min(by: {
                hypot(point.x - $0.rect.midX, point.y - $0.rect.midY)
                    < hypot(point.x - $1.rect.midX, point.y - $1.rect.midY)
            })
    }

    public static func hit(at point: CGPoint, board: ReferenceBoard) -> ReferenceBoardPointerHit? {
        if let intersection = hitIntersection(at: point, board: board) {
            return .intersection(intersection)
        }
        if let gutter = hitGutter(at: point, board: board) {
            return .gutter(gutter)
        }
        return nil
    }

    public static func expandedHitRect(for gutter: ReferenceBoardGutter) -> CGRect {
        gutter.rect.insetBy(
            dx: gutter.axis == .horizontal ? -ReferenceBoardGeometry.gutterHitSlop : 0,
            dy: gutter.axis == .vertical ? -ReferenceBoardGeometry.gutterHitSlop : 0
        )
    }

    public static func resizing(
        board: ReferenceBoard,
        gutter path: ReferenceBoardSplitPath,
        to point: CGPoint
    ) -> ReferenceBoard {
        guard let split = ReferenceBoardLayout.splitBounds(for: board).first(where: { $0.path == path }) else {
            return board
        }
        let gutter = ReferenceBoardGeometry.sanitizedGutter(board.gutter, in: board.bounds)
        var ratio: CGFloat
        switch split.axis {
        case .horizontal:
            let content = max(1, split.bounds.width - gutter)
            ratio = (point.x - split.bounds.minX) / content
        case .vertical:
            let content = max(1, split.bounds.height - gutter)
            ratio = (split.bounds.maxY - point.y) / content
        }
        ratio = clampedRatio(ratio, axis: split.axis, bounds: split.bounds, gutter: gutter)
        guard let layout = ReferenceBoardLayout.updatingRatio(ratio, at: path, in: board.layout) else { return board }
        var next = board
        next.layout = layout
        return next
    }

    public static func resizing(
        board: ReferenceBoard,
        intersection: ReferenceBoardIntersection,
        to point: CGPoint
    ) -> ReferenceBoard {
        var next = resizing(board: board, gutter: intersection.horizontalPath, to: point)
        next = resizing(board: next, gutter: intersection.verticalPath, to: point)
        return next
    }

    public static func equalizing(board: ReferenceBoard, gutter path: ReferenceBoardSplitPath) -> ReferenceBoard {
        guard let layout = ReferenceBoardLayout.updatingRatio(0.5, at: path, in: board.layout) else { return board }
        var next = board
        next.layout = layout
        return next
    }

    public static func equalizing(board: ReferenceBoard, intersection: ReferenceBoardIntersection) -> ReferenceBoard {
        var next = equalizing(board: board, gutter: intersection.horizontalPath)
        next = equalizing(board: next, gutter: intersection.verticalPath)
        return next
    }

    private static func clampedRatio(
        _ ratio: CGFloat,
        axis: ReferenceBoardAxis,
        bounds: CGRect,
        gutter: CGFloat
    ) -> CGFloat {
        let extent = axis == .horizontal ? bounds.width : bounds.height
        let content = max(1, extent - gutter)
        let minimum = min(ReferenceBoardGeometry.minimumTileSize, content / 2)
        let minRatio = minimum / content
        let maxRatio = 1 - minRatio
        let sanitized = ReferenceBoardLayout.clampedRatio(ratio)
        return min(maxRatio, max(minRatio, sanitized))
    }

    private static func distance(from point: CGPoint, to rect: CGRect) -> CGFloat {
        if rect.contains(point) { return 0 }
        let dx = max(0, max(rect.minX - point.x, point.x - rect.maxX))
        let dy = max(0, max(rect.minY - point.y, point.y - rect.maxY))
        return hypot(dx, dy)
    }
}

public struct ReferenceBoardHistory: Equatable, Sendable {
    public private(set) var undoStack: [ReferenceBoardWorkspace] = []
    public private(set) var redoStack: [ReferenceBoardWorkspace] = []
    public var limit = 32

    public init() {}

    public var canUndo: Bool { !undoStack.isEmpty }
    public var canRedo: Bool { !redoStack.isEmpty }

    public mutating func record(_ snapshot: ReferenceBoardWorkspace) {
        if undoStack.last == snapshot { return }
        undoStack.append(snapshot)
        if undoStack.count > limit {
            undoStack.removeFirst(undoStack.count - limit)
        }
        redoStack.removeAll()
    }

    public mutating func undo(current: ReferenceBoardWorkspace) -> ReferenceBoardWorkspace? {
        guard let previous = undoStack.popLast() else { return nil }
        redoStack.append(current)
        return previous
    }

    public mutating func redo(current: ReferenceBoardWorkspace) -> ReferenceBoardWorkspace? {
        guard let next = redoStack.popLast() else { return nil }
        undoStack.append(current)
        return next
    }

    public mutating func removeAll() {
        undoStack.removeAll()
        redoStack.removeAll()
    }
}
