import CoreGraphics
import Foundation

public enum ReferenceBoardEdge: String, CaseIterable, Codable, Sendable {
    case left
    case right
    case top
    case bottom

    public var isHorizontal: Bool { self == .left || self == .right }
}

public enum ReferenceBoardAxis: String, Codable, Sendable {
    /// Leading child sits on the left; trailing child sits on the right.
    case horizontal
    /// Leading child sits on the top; trailing child sits on the bottom.
    case vertical
}

public enum ReferenceBoardPreset: String, CaseIterable, Codable, Sendable {
    case group
    case sideBySide
    case mainAndStack
    case stackAndMain
    case grid
}

/// Path from the layout root. `0` selects the leading child, `1` the trailing child.
public struct ReferenceBoardSplitPath: Hashable, Codable, Sendable {
    public var indices: [Int]

    public init(_ indices: [Int] = []) {
        self.indices = indices
    }
}

public indirect enum ReferenceBoardNode: Equatable, Sendable {
    case tile(UUID)
    case split(axis: ReferenceBoardAxis, ratio: CGFloat, leading: ReferenceBoardNode, trailing: ReferenceBoardNode)

    public var tileIDs: [UUID] {
        switch self {
        case .tile(let id):
            return [id]
        case .split(_, _, let leading, let trailing):
            return leading.tileIDs + trailing.tileIDs
        }
    }

    public var tileCount: Int { tileIDs.count }

    public func contains(_ id: UUID) -> Bool {
        tileIDs.contains(id)
    }
}

public struct ReferenceBoard: Equatable, Sendable, Identifiable {
    public var id: UUID
    public var layout: ReferenceBoardNode
    public var bounds: CGRect
    public var gutter: CGFloat

    public init(id: UUID = UUID(), layout: ReferenceBoardNode, bounds: CGRect, gutter: CGFloat = ReferenceBoardGeometry.defaultGutter) {
        self.id = id
        self.layout = layout
        self.bounds = bounds
        self.gutter = gutter
    }

    public var tileIDs: [UUID] { layout.tileIDs }
}

public struct ReferenceBoardTile: Equatable, Sendable {
    public var id: UUID
    public var frame: CGRect
    public var aspect: CGSize

    public init(id: UUID, frame: CGRect, aspect: CGSize = CGSize(width: 16, height: 9)) {
        self.id = id
        self.frame = frame
        self.aspect = aspect
    }
}

public struct ReferenceBoardWorkspace: Equatable, Sendable {
    public var boards: [ReferenceBoard]
    public var frames: [UUID: CGRect]
    public var aspects: [UUID: CGSize]

    public init(boards: [ReferenceBoard] = [], frames: [UUID: CGRect] = [:], aspects: [UUID: CGSize] = [:]) {
        self.boards = boards
        self.frames = frames
        self.aspects = aspects
    }

    public func board(containing id: UUID) -> ReferenceBoard? {
        boards.first { $0.layout.contains(id) }
    }

    public func boardID(containing id: UUID) -> UUID? {
        board(containing: id)?.id
    }
}

public struct ReferenceBoardSnapProposal: Equatable, Sendable {
    public var draggedID: UUID
    public var targetID: UUID
    public var edge: ReferenceBoardEdge
    public var previewFrames: [UUID: CGRect]
    public var board: ReferenceBoard
}

public struct ReferenceBoardGutter: Equatable, Sendable {
    public var boardID: UUID
    public var path: ReferenceBoardSplitPath
    public var axis: ReferenceBoardAxis
    public var rect: CGRect
}

public struct ReferenceBoardIntersection: Equatable, Sendable {
    public var boardID: UUID
    public var horizontalPath: ReferenceBoardSplitPath
    public var verticalPath: ReferenceBoardSplitPath
    public var rect: CGRect
}

public enum ReferenceBoardGeometry {
    public static let defaultGutter: CGFloat = 8
    public static let snapDistance: CGFloat = 32
    public static let detachDistance: CGFloat = 56
    public static let minimumTileSize: CGFloat = 80
    public static let gutterHitSlop: CGFloat = 10
    public static let intersectionHitSize: CGFloat = 22

    public static func sanitizedGutter(_ gutter: CGFloat, in bounds: CGRect) -> CGFloat {
        let limit = max(0, min(bounds.width, bounds.height) / 8)
        guard gutter.isFinite, gutter >= 0 else { return min(defaultGutter, limit) }
        return min(gutter, limit)
    }

    public static func isUsable(_ rect: CGRect) -> Bool {
        [rect.minX, rect.minY, rect.width, rect.height].allSatisfy(\.isFinite)
            && !rect.isNull && !rect.isInfinite
            && rect.width > 0 && rect.height > 0
    }

    public static func nearlyEqual(_ lhs: CGRect, _ rhs: CGRect, tolerance: CGFloat = 0.5) -> Bool {
        abs(lhs.minX - rhs.minX) <= tolerance
            && abs(lhs.minY - rhs.minY) <= tolerance
            && abs(lhs.width - rhs.width) <= tolerance
            && abs(lhs.height - rhs.height) <= tolerance
    }

    public static func clamped(_ frame: CGRect, to visible: CGRect) -> CGRect {
        guard isUsable(frame), isUsable(visible) else { return frame }
        let width = min(frame.width, visible.width)
        let height = min(frame.height, visible.height)
        let maxX = visible.maxX - width
        let maxY = visible.maxY - height
        return CGRect(
            x: min(max(frame.minX, visible.minX), maxX),
            y: min(max(frame.minY, visible.minY), maxY),
            width: width,
            height: height
        )
    }

    public static func translated(_ frame: CGRect, by delta: CGSize) -> CGRect {
        CGRect(x: frame.minX + delta.width, y: frame.minY + delta.height, width: frame.width, height: frame.height)
    }

    public static func union(_ frames: [CGRect]) -> CGRect? {
        let usable = frames.filter(isUsable)
        guard var result = usable.first else { return nil }
        for frame in usable.dropFirst() {
            result = result.union(frame)
        }
        return isUsable(result) ? result : nil
    }

    public static func displayIndex(for frame: CGRect, screens: [CGRect]) -> Int? {
        FloatingControlsLayout.screenIndex(source: frame, screens: screens)
    }
}
