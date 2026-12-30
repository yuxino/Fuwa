import CoreGraphics
import Foundation

public enum ReferenceBoardSnap {
    public static func proposal(
        draggedID: UUID,
        draggedFrame: CGRect,
        workspace: ReferenceBoardWorkspace,
        visibleFrame: CGRect,
        snapDistance: CGFloat = ReferenceBoardGeometry.snapDistance
    ) -> ReferenceBoardSnapProposal? {
        guard ReferenceBoardGeometry.isUsable(draggedFrame),
              ReferenceBoardGeometry.isUsable(visibleFrame),
              snapDistance.isFinite, snapDistance > 0 else { return nil }

        if workspace.board(containing: draggedID) != nil { return nil }

        var best: (proposal: ReferenceBoardSnapProposal, score: CGFloat)?

        for board in workspace.boards {
            guard board.layout.tileCount + 1 <= 8 else { continue }
            if let candidate = boardProposal(
                draggedID: draggedID,
                draggedFrame: draggedFrame,
                board: board,
                workspace: workspace,
                visibleFrame: visibleFrame,
                snapDistance: snapDistance
            ) {
                let score = candidateScore(draggedFrame: draggedFrame, preview: candidate.previewFrames[draggedID] ?? draggedFrame)
                if best == nil || score < best!.score {
                    best = (candidate, score)
                }
            }
        }

        for (id, frame) in workspace.frames where id != draggedID {
            guard workspace.board(containing: id) == nil,
                  ReferenceBoardGeometry.isUsable(frame) else { continue }
            if let candidate = pairProposal(
                draggedID: draggedID,
                draggedFrame: draggedFrame,
                targetID: id,
                targetFrame: frame,
                workspace: workspace,
                visibleFrame: visibleFrame,
                snapDistance: snapDistance
            ) {
                let score = candidateScore(draggedFrame: draggedFrame, preview: candidate.previewFrames[draggedID] ?? draggedFrame)
                if best == nil || score < best!.score {
                    best = (candidate, score)
                }
            }
        }

        return best?.proposal
    }

    public static func commit(
        _ proposal: ReferenceBoardSnapProposal,
        workspace: ReferenceBoardWorkspace,
        visibleFrame: CGRect
    ) -> ReferenceBoardWorkspace {
        var next = workspace
        next.boards.removeAll { board in
            board.layout.contains(proposal.draggedID) || board.id == proposal.board.id
                || board.tileIDs.contains(where: { proposal.board.layout.contains($0) })
        }
        let fitted = ReferenceBoardLayout.fitted(proposal.board, in: visibleFrame)
        ReferenceBoardLayout.applying(fitted, to: &next)
        return next
    }

    private static func pairProposal(
        draggedID: UUID,
        draggedFrame: CGRect,
        targetID: UUID,
        targetFrame: CGRect,
        workspace: ReferenceBoardWorkspace,
        visibleFrame: CGRect,
        snapDistance: CGFloat
    ) -> ReferenceBoardSnapProposal? {
        guard let edge = nearestEdge(from: draggedFrame, to: targetFrame, snapDistance: snapDistance) else {
            return nil
        }
        let layout = ReferenceBoardLayout.inserting(draggedID, beside: .tile(targetID), edge: edge)
        let bounds = pairedBounds(dragged: draggedFrame, target: targetFrame, edge: edge, visible: visibleFrame)
        let board = ReferenceBoardLayout.fitted(
            ReferenceBoard(layout: layout, bounds: bounds, gutter: ReferenceBoardGeometry.defaultGutter),
            in: visibleFrame
        )
        var preview = workspace.frames
        for (id, frame) in ReferenceBoardLayout.frames(for: board) {
            preview[id] = frame
        }
        return ReferenceBoardSnapProposal(
            draggedID: draggedID,
            targetID: targetID,
            edge: edge,
            previewFrames: preview,
            board: board
        )
    }

    private static func boardProposal(
        draggedID: UUID,
        draggedFrame: CGRect,
        board: ReferenceBoard,
        workspace: ReferenceBoardWorkspace,
        visibleFrame: CGRect,
        snapDistance: CGFloat
    ) -> ReferenceBoardSnapProposal? {
        let tileFrames = ReferenceBoardLayout.frames(for: board)
        var best: (edge: ReferenceBoardEdge, tileID: UUID, score: CGFloat, splitTile: Bool)?

        if let outer = nearestEdge(from: draggedFrame, to: board.bounds, snapDistance: snapDistance),
           let firstTile = board.tileIDs.first {
            let score = edgeDistance(from: draggedFrame, to: board.bounds, edge: outer)
            best = (outer, firstTile, score, false)
        }

        let draggedOutsideBoard = !board.bounds.insetBy(dx: -1, dy: -1).contains(
            CGPoint(x: draggedFrame.midX, y: draggedFrame.midY)
        )
        for (tileID, tileFrame) in tileFrames {
            guard let edge = nearestEdge(from: draggedFrame, to: tileFrame, snapDistance: snapDistance) else { continue }
            // Approaching from outside should dock to the board edge instead of
            // splitting whichever tile happens to be a point closer.
            if draggedOutsideBoard, best?.splitTile == false { continue }
            let score = edgeDistance(from: draggedFrame, to: tileFrame, edge: edge)
            if best == nil || score + 0.5 < best!.score {
                best = (edge, tileID, score, true)
            }
        }

        guard let best else { return nil }

        let layout: ReferenceBoardNode
        var bounds = board.bounds
        if best.splitTile, let split = ReferenceBoardLayout.inserting(
            draggedID, into: board.layout, splitting: best.tileID, edge: best.edge
        ) {
            layout = split
        } else {
            layout = ReferenceBoardLayout.inserting(draggedID, beside: board.layout, edge: best.edge)
            bounds = expanded(board.bounds, toward: best.edge, including: draggedFrame, gutter: board.gutter)
        }

        let nextBoard = ReferenceBoardLayout.fitted(
            ReferenceBoard(id: board.id, layout: layout, bounds: bounds, gutter: board.gutter),
            in: visibleFrame
        )
        var preview = workspace.frames
        for (id, frame) in ReferenceBoardLayout.frames(for: nextBoard) {
            preview[id] = frame
        }
        return ReferenceBoardSnapProposal(
            draggedID: draggedID,
            targetID: best.tileID,
            edge: best.edge,
            previewFrames: preview,
            board: nextBoard
        )
    }

    static func nearestEdge(from dragged: CGRect, to target: CGRect, snapDistance: CGFloat) -> ReferenceBoardEdge? {
        let candidates: [(ReferenceBoardEdge, CGFloat, Bool)] = [
            (.left, abs(dragged.maxX - target.minX), verticalOverlap(dragged, target)),
            (.right, abs(dragged.minX - target.maxX), verticalOverlap(dragged, target)),
            (.top, abs(dragged.minY - target.maxY), horizontalOverlap(dragged, target)),
            (.bottom, abs(dragged.maxY - target.minY), horizontalOverlap(dragged, target))
        ]
        let viable = candidates.filter { $0.1 <= snapDistance && $0.2 }
        return viable.min(by: { $0.1 < $1.1 })?.0
    }

    private static func edgeDistance(from dragged: CGRect, to target: CGRect, edge: ReferenceBoardEdge) -> CGFloat {
        switch edge {
        case .left: abs(dragged.maxX - target.minX)
        case .right: abs(dragged.minX - target.maxX)
        case .top: abs(dragged.minY - target.maxY)
        case .bottom: abs(dragged.maxY - target.minY)
        }
    }

    private static func verticalOverlap(_ lhs: CGRect, _ rhs: CGRect) -> Bool {
        min(lhs.maxY, rhs.maxY) - max(lhs.minY, rhs.minY) >= min(24, min(lhs.height, rhs.height) * 0.25)
    }

    private static func horizontalOverlap(_ lhs: CGRect, _ rhs: CGRect) -> Bool {
        min(lhs.maxX, rhs.maxX) - max(lhs.minX, rhs.minX) >= min(24, min(lhs.width, rhs.width) * 0.25)
    }

    private static func pairedBounds(dragged: CGRect, target: CGRect, edge: ReferenceBoardEdge, visible: CGRect) -> CGRect {
        let gutter = ReferenceBoardGeometry.defaultGutter
        var bounds: CGRect
        switch edge {
        case .left, .right:
            let height = max(dragged.height, target.height)
            let width = dragged.width + gutter + target.width
            let y = min(dragged.minY, target.minY)
            let x = min(dragged.minX, target.minX)
            bounds = CGRect(x: x, y: y, width: width, height: height)
        case .top, .bottom:
            let width = max(dragged.width, target.width)
            let height = dragged.height + gutter + target.height
            let x = min(dragged.minX, target.minX)
            let y = min(dragged.minY, target.minY)
            bounds = CGRect(x: x, y: y, width: width, height: height)
        }
        if ReferenceBoardGeometry.isUsable(visible) {
            if bounds.width > visible.width || bounds.height > visible.height {
                let scale = min(visible.width / bounds.width, visible.height / bounds.height, 1)
                bounds.size = CGSize(width: bounds.width * scale, height: bounds.height * scale)
            }
            bounds = ReferenceBoardGeometry.clamped(bounds, to: visible)
        }
        return bounds
    }

    private static func expanded(_ bounds: CGRect, toward edge: ReferenceBoardEdge, including dragged: CGRect, gutter: CGFloat) -> CGRect {
        switch edge {
        case .left:
            let width = dragged.width + gutter + bounds.width
            return CGRect(x: bounds.minX - dragged.width - gutter, y: min(bounds.minY, dragged.minY),
                          width: width, height: max(bounds.maxY, dragged.maxY) - min(bounds.minY, dragged.minY))
        case .right:
            let width = bounds.width + gutter + dragged.width
            return CGRect(x: bounds.minX, y: min(bounds.minY, dragged.minY),
                          width: width, height: max(bounds.maxY, dragged.maxY) - min(bounds.minY, dragged.minY))
        case .top:
            let height = dragged.height + gutter + bounds.height
            return CGRect(x: min(bounds.minX, dragged.minX), y: bounds.minY,
                          width: max(bounds.maxX, dragged.maxX) - min(bounds.minX, dragged.minX),
                          height: height)
        case .bottom:
            let height = bounds.height + gutter + dragged.height
            return CGRect(x: min(bounds.minX, dragged.minX), y: bounds.minY - dragged.height - gutter,
                          width: max(bounds.maxX, dragged.maxX) - min(bounds.minX, dragged.minX),
                          height: height)
        }
    }

    private static func candidateScore(draggedFrame: CGRect, preview: CGRect) -> CGFloat {
        hypot(preview.midX - draggedFrame.midX, preview.midY - draggedFrame.midY)
    }
}

public enum ReferenceBoardDetach {
    /// Group drags keep the board together. Tear-off is a separate gesture:
    /// the rest of the board stays put and the tile must travel past `threshold`
    /// with its centre outside the board.
    public static func shouldDetach(
        draggedFrame: CGRect,
        boardBounds: CGRect,
        translation: CGSize,
        tearsOff: Bool,
        threshold: CGFloat = ReferenceBoardGeometry.detachDistance
    ) -> Bool {
        guard tearsOff,
              ReferenceBoardGeometry.isUsable(draggedFrame),
              ReferenceBoardGeometry.isUsable(boardBounds),
              threshold.isFinite, threshold > 0 else { return false }
        let distance = hypot(translation.width, translation.height)
        guard distance >= threshold else { return false }
        let center = CGPoint(x: draggedFrame.midX, y: draggedFrame.midY)
        return !boardBounds.insetBy(dx: -8, dy: -8).contains(center)
    }

    public static func shouldDetachAfterClamp(
        pointer: CGPoint,
        movedBoardBounds: CGRect,
        translation: CGSize,
        threshold: CGFloat = ReferenceBoardGeometry.detachDistance
    ) -> Bool {
        guard ReferenceBoardGeometry.isUsable(movedBoardBounds),
              pointer.x.isFinite, pointer.y.isFinite,
              threshold.isFinite, threshold > 0 else { return false }
        let distance = hypot(translation.width, translation.height)
        guard distance >= threshold else { return false }
        return !movedBoardBounds.insetBy(dx: -threshold, dy: -threshold).contains(pointer)
    }

    public static func detaching(
        _ id: UUID,
        from workspace: ReferenceBoardWorkspace,
        detachedFrame: CGRect,
        visibleFrame: CGRect
    ) -> ReferenceBoardWorkspace {
        var next = workspace
        next.frames[id] = ReferenceBoardGeometry.isUsable(visibleFrame)
            ? ReferenceBoardGeometry.clamped(detachedFrame, to: visibleFrame)
            : detachedFrame
        guard let board = workspace.board(containing: id) else { return next }
        next.boards.removeAll { $0.id == board.id }
        guard let remaining = ReferenceBoardLayout.removing(id, from: board.layout) else {
            return next
        }
        if remaining.tileCount < 2 {
            if let leftover = remaining.tileIDs.first, let frame = workspace.frames[leftover] ?? ReferenceBoardLayout.frames(for: board)[leftover] {
                next.frames[leftover] = frame
            }
            return next
        }
        let rebuilt = ReferenceBoardLayout.fitted(
            ReferenceBoard(id: board.id, layout: remaining, bounds: board.bounds, gutter: board.gutter),
            in: visibleFrame
        )
        ReferenceBoardLayout.applying(rebuilt, to: &next)
        return next
    }
}

public enum ReferenceBoardMove {
    public static func moving(
        boardID: UUID,
        by delta: CGSize,
        workspace: ReferenceBoardWorkspace,
        visibleFrame: CGRect
    ) -> ReferenceBoardWorkspace {
        guard delta.width.isFinite, delta.height.isFinite,
              let board = workspace.boards.first(where: { $0.id == boardID }) else { return workspace }
        var next = workspace
        var moved = board
        moved.bounds = ReferenceBoardGeometry.translated(board.bounds, by: delta)
        moved = ReferenceBoardLayout.fitted(moved, in: visibleFrame)
        ReferenceBoardLayout.applying(moved, to: &next)
        return next
    }
}
