import CoreGraphics
import Foundation

public enum ReferenceBoardLayout {
    public static func frames(for board: ReferenceBoard) -> [UUID: CGRect] {
        guard ReferenceBoardGeometry.isUsable(board.bounds) else {
            return Dictionary(uniqueKeysWithValues: board.tileIDs.map { ($0, CGRect.zero) })
        }
        let gutter = ReferenceBoardGeometry.sanitizedGutter(board.gutter, in: board.bounds)
        var result: [UUID: CGRect] = [:]
        layout(board.layout, in: board.bounds, gutter: gutter, into: &result)
        return result
    }

    public static func applying(_ board: ReferenceBoard, to workspace: inout ReferenceBoardWorkspace) {
        let laidOut = frames(for: board)
        if let index = workspace.boards.firstIndex(where: { $0.id == board.id }) {
            workspace.boards[index] = board
        } else {
            workspace.boards.append(board)
        }
        for (id, frame) in laidOut {
            workspace.frames[id] = frame
        }
    }

    public static func fitted(_ board: ReferenceBoard, in visible: CGRect) -> ReferenceBoard {
        var board = board
        guard ReferenceBoardGeometry.isUsable(visible), ReferenceBoardGeometry.isUsable(board.bounds) else {
            return board
        }
        var bounds = board.bounds
        if bounds.width > visible.width || bounds.height > visible.height {
            let scale = min(1, visible.width / bounds.width, visible.height / bounds.height)
            bounds.size = CGSize(width: bounds.width * scale, height: bounds.height * scale)
        }
        board.bounds = ReferenceBoardGeometry.clamped(bounds, to: visible)
        board.gutter = ReferenceBoardGeometry.sanitizedGutter(board.gutter, in: board.bounds)
        return board
    }

    public static func preset(
        _ preset: ReferenceBoardPreset,
        tiles: [ReferenceBoardTile],
        in visible: CGRect,
        gutter: CGFloat = ReferenceBoardGeometry.defaultGutter
    ) -> ReferenceBoard? {
        let tiles = tiles.filter { ReferenceBoardGeometry.isUsable($0.frame) }
        guard tiles.count >= 2, tiles.count <= 8, ReferenceBoardGeometry.isUsable(visible) else { return nil }

        let resolved: ReferenceBoardPreset
        switch preset {
        case .group:
            resolved = automaticPreset(for: tiles.count)
        default:
            resolved = preset
        }

        guard let layout = layoutNode(for: resolved, ids: tiles.map(\.id)) else { return nil }
        let union = ReferenceBoardGeometry.union(tiles.map(\.frame)) ?? tiles[0].frame
        var bounds = union
        let margin: CGFloat = 16
        let available = visible.insetBy(dx: min(margin, visible.width / 10), dy: min(margin, visible.height / 10))
        if ReferenceBoardGeometry.isUsable(available) {
            if bounds.width > available.width || bounds.height > available.height {
                let scale = min(available.width / bounds.width, available.height / bounds.height)
                bounds.size = CGSize(width: bounds.width * scale, height: bounds.height * scale)
            }
            bounds = ReferenceBoardGeometry.clamped(bounds, to: available)
        }
        let board = ReferenceBoard(layout: layout, bounds: bounds, gutter: gutter)
        return fitted(board, in: visible)
    }

    public static func automaticPreset(for count: Int) -> ReferenceBoardPreset {
        switch count {
        case 2: .sideBySide
        case 3: .mainAndStack
        default: .grid
        }
    }

    public static func layoutNode(for preset: ReferenceBoardPreset, ids: [UUID]) -> ReferenceBoardNode? {
        guard ids.count >= 2 else { return nil }
        switch preset {
        case .group:
            return layoutNode(for: automaticPreset(for: ids.count), ids: ids)
        case .sideBySide:
            return balancedSplit(axis: .horizontal, ids: ids)
        case .mainAndStack:
            guard ids.count >= 2 else { return nil }
            if ids.count == 2 { return balancedSplit(axis: .horizontal, ids: ids) }
            let rest = Array(ids.dropFirst())
            guard let stack = balancedSplit(axis: .vertical, ids: rest) else { return nil }
            return .split(axis: .horizontal, ratio: ids.count == 3 ? 0.58 : 0.5, leading: .tile(ids[0]), trailing: stack)
        case .stackAndMain:
            guard ids.count >= 2 else { return nil }
            if ids.count == 2 { return balancedSplit(axis: .horizontal, ids: ids) }
            let rest = Array(ids.dropLast())
            guard let stack = balancedSplit(axis: .vertical, ids: rest) else { return nil }
            return .split(axis: .horizontal, ratio: ids.count == 3 ? 0.42 : 0.5, leading: stack, trailing: .tile(ids[ids.count - 1]))
        case .grid:
            return grid(ids: ids)
        }
    }

    public static func inserting(
        _ draggedID: UUID,
        beside target: ReferenceBoardNode,
        edge: ReferenceBoardEdge
    ) -> ReferenceBoardNode {
        let axis: ReferenceBoardAxis = edge.isHorizontal ? .horizontal : .vertical
        let draggedFirst = edge == .left || edge == .top
        let dragged = ReferenceBoardNode.tile(draggedID)
        if draggedFirst {
            return .split(axis: axis, ratio: 0.5, leading: dragged, trailing: target)
        }
        return .split(axis: axis, ratio: 0.5, leading: target, trailing: dragged)
    }

    public static func inserting(
        _ draggedID: UUID,
        into layout: ReferenceBoardNode,
        splitting tileID: UUID,
        edge: ReferenceBoardEdge
    ) -> ReferenceBoardNode? {
        guard layout.contains(tileID), !layout.contains(draggedID) else { return nil }
        return replace(tileID, in: layout) { current in
            inserting(draggedID, beside: current, edge: edge)
        }
    }

    public static func removing(_ id: UUID, from layout: ReferenceBoardNode) -> ReferenceBoardNode? {
        switch layout {
        case .tile(let tileID):
            return tileID == id ? nil : layout
        case .split(let axis, let ratio, let leading, let trailing):
            let nextLeading = removing(id, from: leading)
            let nextTrailing = removing(id, from: trailing)
            switch (nextLeading, nextTrailing) {
            case (nil, nil):
                return nil
            case (nil, let remaining?):
                return remaining
            case (let remaining?, nil):
                return remaining
            case (let nextLeading?, let nextTrailing?):
                return .split(axis: axis, ratio: ratio, leading: nextLeading, trailing: nextTrailing)
            }
        }
    }

    public static func updatingRatio(
        _ ratio: CGFloat,
        at path: ReferenceBoardSplitPath,
        in layout: ReferenceBoardNode
    ) -> ReferenceBoardNode? {
        update(layout, path: path.indices) { node in
            guard case .split(let axis, _, let leading, let trailing) = node else { return nil }
            return .split(axis: axis, ratio: clampedRatio(ratio), leading: leading, trailing: trailing)
        }
    }

    public static func ratio(at path: ReferenceBoardSplitPath, in layout: ReferenceBoardNode) -> CGFloat? {
        node(at: path.indices, in: layout).flatMap { node in
            if case .split(_, let ratio, _, _) = node { return ratio }
            return nil
        }
    }

    public static func splitBounds(
        for board: ReferenceBoard
    ) -> [(path: ReferenceBoardSplitPath, axis: ReferenceBoardAxis, bounds: CGRect, ratio: CGFloat)] {
        guard ReferenceBoardGeometry.isUsable(board.bounds) else { return [] }
        let gutter = ReferenceBoardGeometry.sanitizedGutter(board.gutter, in: board.bounds)
        var result: [(ReferenceBoardSplitPath, ReferenceBoardAxis, CGRect, CGFloat)] = []
        collectSplits(board.layout, path: [], bounds: board.bounds, gutter: gutter, into: &result)
        return result
    }

    private static func layout(
        _ node: ReferenceBoardNode,
        in bounds: CGRect,
        gutter: CGFloat,
        into result: inout [UUID: CGRect]
    ) {
        switch node {
        case .tile(let id):
            result[id] = bounds
        case .split(let axis, let ratio, let leading, let trailing):
            let children = childBounds(axis: axis, ratio: ratio, bounds: bounds, gutter: gutter)
            layout(leading, in: children.leading, gutter: gutter, into: &result)
            layout(trailing, in: children.trailing, gutter: gutter, into: &result)
        }
    }

    static func childBounds(
        axis: ReferenceBoardAxis,
        ratio: CGFloat,
        bounds: CGRect,
        gutter: CGFloat
    ) -> (leading: CGRect, trailing: CGRect, gutter: CGRect) {
        let ratio = clampedRatio(ratio)
        switch axis {
        case .horizontal:
            let content = max(0, bounds.width - gutter)
            let leadingWidth = content * ratio
            let trailingWidth = content - leadingWidth
            let leading = CGRect(x: bounds.minX, y: bounds.minY, width: leadingWidth, height: bounds.height)
            let gutterRect = CGRect(x: bounds.minX + leadingWidth, y: bounds.minY, width: gutter, height: bounds.height)
            let trailing = CGRect(x: gutterRect.maxX, y: bounds.minY, width: trailingWidth, height: bounds.height)
            return (leading, trailing, gutterRect)
        case .vertical:
            let content = max(0, bounds.height - gutter)
            let leadingHeight = content * ratio
            let trailingHeight = content - leadingHeight
            let leading = CGRect(x: bounds.minX, y: bounds.maxY - leadingHeight, width: bounds.width, height: leadingHeight)
            let gutterRect = CGRect(x: bounds.minX, y: leading.minY - gutter, width: bounds.width, height: gutter)
            let trailing = CGRect(x: bounds.minX, y: bounds.minY, width: bounds.width, height: trailingHeight)
            return (leading, trailing, gutterRect)
        }
    }

    static func clampedRatio(_ ratio: CGFloat) -> CGFloat {
        guard ratio.isFinite else { return 0.5 }
        return min(0.9, max(0.1, ratio))
    }

    private static func balancedSplit(axis: ReferenceBoardAxis, ids: [UUID]) -> ReferenceBoardNode? {
        guard let first = ids.first else { return nil }
        if ids.count == 1 { return .tile(first) }
        let mid = ids.count / 2
        guard let leading = balancedSplit(axis: axis, ids: Array(ids[..<mid])),
              let trailing = balancedSplit(axis: axis, ids: Array(ids[mid...])) else { return nil }
        let ratio = CGFloat(mid) / CGFloat(ids.count)
        return .split(axis: axis, ratio: ratio, leading: leading, trailing: trailing)
    }

    private static func grid(ids: [UUID]) -> ReferenceBoardNode? {
        guard ids.count >= 2 else { return nil }
        let columns = ids.count <= 2 ? ids.count : (ids.count <= 4 ? 2 : 3)
        var rows: [[UUID]] = []
        var index = 0
        while index < ids.count {
            let end = min(ids.count, index + columns)
            rows.append(Array(ids[index..<end]))
            index = end
        }
        let rowNodes = rows.compactMap { balancedSplit(axis: .horizontal, ids: $0) }
        return stacked(rowNodes)
    }

    private static func stacked(_ nodes: [ReferenceBoardNode]) -> ReferenceBoardNode? {
        guard let first = nodes.first else { return nil }
        if nodes.count == 1 { return first }
        let mid = nodes.count / 2
        guard let leading = stacked(Array(nodes[..<mid])),
              let trailing = stacked(Array(nodes[mid...])) else { return nil }
        let ratio = CGFloat(mid) / CGFloat(nodes.count)
        return .split(axis: .vertical, ratio: ratio, leading: leading, trailing: trailing)
    }

    private static func replace(
        _ id: UUID,
        in layout: ReferenceBoardNode,
        with transform: (ReferenceBoardNode) -> ReferenceBoardNode
    ) -> ReferenceBoardNode {
        switch layout {
        case .tile(let tileID):
            return tileID == id ? transform(layout) : layout
        case .split(let axis, let ratio, let leading, let trailing):
            return .split(
                axis: axis,
                ratio: ratio,
                leading: replace(id, in: leading, with: transform),
                trailing: replace(id, in: trailing, with: transform)
            )
        }
    }

    private static func node(at path: [Int], in layout: ReferenceBoardNode) -> ReferenceBoardNode? {
        guard let first = path.first else { return layout }
        guard case .split(_, _, let leading, let trailing) = layout else { return nil }
        let child = first == 0 ? leading : trailing
        return node(at: Array(path.dropFirst()), in: child)
    }

    private static func update(
        _ layout: ReferenceBoardNode,
        path: [Int],
        transform: (ReferenceBoardNode) -> ReferenceBoardNode?
    ) -> ReferenceBoardNode? {
        guard let first = path.first else { return transform(layout) }
        guard case .split(let axis, let ratio, let leading, let trailing) = layout else { return nil }
        if first == 0 {
            guard let next = update(leading, path: Array(path.dropFirst()), transform: transform) else { return nil }
            return .split(axis: axis, ratio: ratio, leading: next, trailing: trailing)
        }
        guard let next = update(trailing, path: Array(path.dropFirst()), transform: transform) else { return nil }
        return .split(axis: axis, ratio: ratio, leading: leading, trailing: next)
    }

    private static func collectSplits(
        _ node: ReferenceBoardNode,
        path: [Int],
        bounds: CGRect,
        gutter: CGFloat,
        into result: inout [(ReferenceBoardSplitPath, ReferenceBoardAxis, CGRect, CGFloat)]
    ) {
        guard case .split(let axis, let ratio, let leading, let trailing) = node else { return }
        result.append((ReferenceBoardSplitPath(path), axis, bounds, ratio))
        let children = childBounds(axis: axis, ratio: ratio, bounds: bounds, gutter: gutter)
        collectSplits(leading, path: path + [0], bounds: children.leading, gutter: gutter, into: &result)
        collectSplits(trailing, path: path + [1], bounds: children.trailing, gutter: gutter, into: &result)
    }
}
