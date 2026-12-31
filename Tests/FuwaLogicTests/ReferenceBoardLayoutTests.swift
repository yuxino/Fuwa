import CoreGraphics
import Foundation
import FuwaCore

func runReferenceBoardLayoutTests(runner: inout LogicTestRunner) {
    let ids = (0..<4).map { _ in UUID() }

    if let layout = ReferenceBoardLayout.layoutNode(for: .sideBySide, ids: Array(ids.prefix(2))) {
        let board = ReferenceBoard(layout: layout, bounds: CGRect(x: 40, y: 80, width: 640, height: 240), gutter: 8)
        let frames = ReferenceBoardLayout.frames(for: board)
        runner.expect(frames.count == 2, "a two-window board lays out both tiles")
        if let left = frames[ids[0]], let right = frames[ids[1]] {
            runner.expect(abs(right.minX - left.maxX - 8) < 0.001, "side-by-side tiles keep a uniform 8-point gutter")
            runner.expect(abs(left.minY - right.minY) < 0.001 && abs(left.height - right.height) < 0.001,
                          "side-by-side tiles share the board height")
            runner.expect(abs(left.minX - board.bounds.minX) < 0.001 && abs(right.maxX - board.bounds.maxX) < 0.001,
                          "side-by-side tiles fill the board bounds")
            runner.expect(!left.intersects(right), "board tiles never overlap")
        }
    } else {
        runner.expect(false, "side-by-side layout should exist for two tiles")
    }

    if let layout = ReferenceBoardLayout.layoutNode(for: .mainAndStack, ids: Array(ids.prefix(3))) {
        let board = ReferenceBoard(layout: layout, bounds: CGRect(x: -200, y: 40, width: 720, height: 400), gutter: 8)
        let frames = ReferenceBoardLayout.frames(for: board)
        runner.expect(frames.count == 3, "a 1+2 board lays out three tiles")
        if let main = frames[ids[0]], let top = frames[ids[1]], let bottom = frames[ids[2]] {
            runner.expect(main.maxX + 8 <= top.minX + 0.001, "the main tile stays left of the stack")
            runner.expect(abs(top.minX - bottom.minX) < 0.001, "stacked tiles share a column")
            runner.expect(abs(top.minY - bottom.maxY - 8) < 0.001, "stacked tiles keep the same gutter")
            runner.expect(top.maxY > bottom.maxY, "the first stacked tile sits above the second in AppKit coordinates")
            runner.expect(board.bounds.contains(main) && board.bounds.contains(top) && board.bounds.contains(bottom),
                          "1+2 tiles remain inside a board on a display left of the origin")
        }
        let gutters = ReferenceBoardResize.gutters(for: board)
        runner.expect(gutters.count == 2, "a 1+2 board exposes a column gutter and a stack gutter")
        runner.expect(ReferenceBoardResize.intersections(for: board).count == 1,
                      "a 1+2 board exposes one T intersection")
    } else {
        runner.expect(false, "main-and-stack layout should exist for three tiles")
    }

    if let layout = ReferenceBoardLayout.layoutNode(for: .stackAndMain, ids: Array(ids.prefix(3))) {
        let board = ReferenceBoard(layout: layout, bounds: CGRect(x: 20, y: 20, width: 700, height: 380), gutter: 8)
        let frames = ReferenceBoardLayout.frames(for: board)
        if let leftTop = frames[ids[0]], let main = frames[ids[2]] {
            runner.expect(leftTop.maxX < main.minX, "a 2+1 board keeps the stack on the left")
        } else {
            runner.expect(false, "2+1 frames should include the stacked tiles and the main tile")
        }
    }

    if let layout = ReferenceBoardLayout.layoutNode(for: .grid, ids: ids) {
        let board = ReferenceBoard(layout: layout, bounds: CGRect(x: 100, y: -50, width: 800, height: 500), gutter: 8)
        let frames = ReferenceBoardLayout.frames(for: board)
        runner.expect(frames.count == 4, "a 2x2 board lays out four tiles")
        let values = ids.compactMap { frames[$0] }
        runner.expect(values.allSatisfy { board.bounds.insetBy(dx: -0.5, dy: -0.5).contains($0) },
                      "2x2 tiles stay inside the board on a display below the origin")
        for (index, frame) in values.enumerated() {
            for other in values.dropFirst(index + 1) {
                runner.expect(!frame.intersects(other), "2x2 tiles do not overlap")
            }
        }
        runner.expect(ReferenceBoardResize.gutters(for: board).count >= 3, "a 2x2 board exposes row and column gutters")
        runner.expect(!ReferenceBoardResize.intersections(for: board).isEmpty, "a 2x2 board exposes a cross intersection")
    } else {
        runner.expect(false, "grid layout should exist for four tiles")
    }

    let eight = (0..<8).map { _ in UUID() }
    if let layout = ReferenceBoardLayout.layoutNode(for: .grid, ids: eight) {
        runner.expect(layout.tileCount == 8, "grid layout accepts Fuwa's eight-pin limit")
        let board = ReferenceBoard(layout: layout, bounds: CGRect(x: 0, y: 0, width: 960, height: 640), gutter: 8)
        let frames = Array(ReferenceBoardLayout.frames(for: board).values)
        runner.expect(frames.count == 8, "eight tiles all receive frames")
        runner.expect(frames.allSatisfy { $0.width > 0 && $0.height > 0 }, "eight-tile frames stay positive")
    }

    runner.expect(ReferenceBoardLayout.layoutNode(for: .sideBySide, ids: [ids[0]]) == nil,
                  "a single tile cannot form a board preset")
    runner.expect(ReferenceBoardLayout.frames(for: ReferenceBoard(layout: .tile(ids[0]), bounds: .zero)).values.allSatisfy { $0 == .zero },
                  "invalid board bounds produce empty frames")
}

func runReferenceBoardSnapTests(runner: inout LogicTestRunner) {
    let first = UUID()
    let second = UUID()
    let third = UUID()
    let visible = CGRect(x: -1_280, y: 0, width: 1_280, height: 800)
    let left = CGRect(x: -1_000, y: 200, width: 240, height: 160)
    let right = CGRect(x: -752, y: 204, width: 240, height: 160)

    var workspace = ReferenceBoardWorkspace(
        frames: [first: left, second: right],
        aspects: [first: CGSize(width: 3, height: 2), second: CGSize(width: 3, height: 2)]
    )
    let proposal = ReferenceBoardSnap.proposal(
        draggedID: second, draggedFrame: right, workspace: workspace, visibleFrame: visible
    )
    runner.expect(proposal?.edge == .right, "dragging a window to another's right edge proposes a right snap")
    if let proposal {
        workspace = ReferenceBoardSnap.commit(proposal, workspace: workspace, visibleFrame: visible)
        runner.expect(workspace.boards.count == 1, "releasing a snap creates one board")
        runner.expect(workspace.board(containing: first) != nil && workspace.board(containing: second) != nil,
                      "both windows join the snapped board")
        if let a = workspace.frames[first], let b = workspace.frames[second] {
            runner.expect(abs(b.minX - a.maxX - 8) < 0.6, "snapped windows keep the board gutter")
            runner.expect(visible.insetBy(dx: -1, dy: -1).contains(a) && visible.insetBy(dx: -1, dy: -1).contains(b),
                          "snapped frames stay on a secondary display with negative X")
        }
    }

    let far = CGRect(x: -400, y: 40, width: 200, height: 120)
    runner.expect(
        ReferenceBoardSnap.proposal(
            draggedID: third, draggedFrame: far,
            workspace: ReferenceBoardWorkspace(frames: [first: left, third: far]),
            visibleFrame: visible
        ) == nil,
        "windows farther than the snap distance stay independent"
    )

    let stacked = CGRect(x: -1_000, y: 368, width: 240, height: 160)
    let topProposal = ReferenceBoardSnap.proposal(
        draggedID: third, draggedFrame: stacked,
        workspace: ReferenceBoardWorkspace(frames: [first: left, third: stacked]),
        visibleFrame: visible
    )
    runner.expect(topProposal?.edge == .top, "dragging above another window proposes a top snap")

    if let board = workspace.boards.first, let attached = workspace.frames[first] {
        let incoming = CGRect(x: attached.maxX + 10, y: attached.minY, width: 180, height: 140)
        var three = workspace
        three.frames[third] = incoming
        let join = ReferenceBoardSnap.proposal(
            draggedID: third, draggedFrame: incoming, workspace: three, visibleFrame: visible
        )
        runner.expect(join != nil, "a third window can snap onto an existing board")
        if let join {
            three = ReferenceBoardSnap.commit(join, workspace: three, visibleFrame: visible)
            runner.expect(three.boards.first?.tileIDs.count == 3, "joining a board grows it to three tiles")
            runner.expect(three.boards.first?.id == board.id, "joining keeps the existing board identity")
        }
    }
}

func runReferenceBoardResizeTests(runner: inout LogicTestRunner) {
    let ids = (0..<4).map { _ in UUID() }
    guard let pair = ReferenceBoardLayout.layoutNode(for: .sideBySide, ids: Array(ids.prefix(2))) else {
        runner.expect(false, "resize tests need a two-window layout")
        return
    }
    var board = ReferenceBoard(layout: pair, bounds: CGRect(x: 0, y: 0, width: 408, height: 200), gutter: 8)
    let gutter = ReferenceBoardResize.gutters(for: board).first
    runner.expect(gutter != nil, "a two-window board has a resize gutter")
    if let gutter {
        runner.expect(ReferenceBoardResize.hitGutter(at: CGPoint(x: gutter.rect.midX, y: gutter.rect.midY), board: board) != nil,
                      "hovering the gutter hits the resize handle")
        runner.expect(
            ReferenceBoardResize.hitGutter(
                at: CGPoint(x: gutter.rect.midX + 9, y: gutter.rect.midY), board: board
            ) != nil,
            "gutter hit-testing stays forgiving a few points into the neighbouring tile"
        )
        if let left = ReferenceBoardLayout.frames(for: board)[ids[0]] {
            runner.expect(
                ReferenceBoardResize.hit(at: CGPoint(x: left.midX, y: left.midY), board: board) == nil,
                "the centre of a tile is reserved for moving the reference, not resizing"
            )
        }
        board = ReferenceBoardResize.resizing(board: board, gutter: gutter.path, to: CGPoint(x: 140, y: 100))
        let frames = ReferenceBoardLayout.frames(for: board)
        if let left = frames[ids[0]], let right = frames[ids[1]] {
            runner.expect(abs(right.minX - left.maxX - 8) < 0.001, "gutter resize keeps the uniform gap")
            runner.expect(left.width < right.width, "dragging the gutter left shrinks the leading tile")
            runner.expect(left.width >= 80 && right.width >= 80, "gutter resize respects the minimum tile size")
        }
        board = ReferenceBoardResize.equalizing(board: board, gutter: gutter.path)
        let equal = ReferenceBoardLayout.frames(for: board)
        if let left = equal[ids[0]], let right = equal[ids[1]] {
            runner.expect(abs(left.width - right.width) < 0.6, "double-clicking a gutter restores equal proportions")
        }
    }

    guard let triple = ReferenceBoardLayout.layoutNode(for: .mainAndStack, ids: Array(ids.prefix(3))) else {
        runner.expect(false, "intersection tests need a 1+2 layout")
        return
    }
    var tripleBoard = ReferenceBoard(layout: triple, bounds: CGRect(x: 10, y: 10, width: 608, height: 408), gutter: 8)
    guard let intersection = ReferenceBoardResize.intersections(for: tripleBoard).first else {
        runner.expect(false, "a 1+2 layout should expose an intersection")
        return
    }
    tripleBoard = ReferenceBoardResize.resizing(
        board: tripleBoard, intersection: intersection, to: CGPoint(x: intersection.rect.midX + 40, y: intersection.rect.midY - 30)
    )
    let resized = ReferenceBoardLayout.frames(for: tripleBoard)
    runner.expect(resized.count == 3, "intersection resize keeps all three tiles")
    if let main = resized[ids[0]], let top = resized[ids[1]], let bottom = resized[ids[2]] {
        runner.expect(abs(top.minX - main.maxX - 8) < 0.6, "intersection resize preserves the column gutter")
        runner.expect(abs(top.minY - bottom.maxY - 8) < 0.6, "intersection resize preserves the row gutter")
        runner.expect(main.width > 80 && top.height > 80 && bottom.height > 80, "intersection resize keeps usable tiles")
    }

    guard let grid = ReferenceBoardLayout.layoutNode(for: .grid, ids: ids) else { return }
    let gridBoard = ReferenceBoard(layout: grid, bounds: CGRect(x: 0, y: 0, width: 808, height: 508), gutter: 8)
    runner.expect(!ReferenceBoardResize.intersections(for: gridBoard).isEmpty,
                  "a four-window grid exposes a cross intersection for two-axis dragging")
    if let cross = ReferenceBoardResize.intersections(for: gridBoard).first {
        if case .intersection(let hit) = ReferenceBoardResize.hit(
            at: CGPoint(x: cross.rect.midX, y: cross.rect.midY), board: gridBoard
        ) {
            runner.expect(
                hit.horizontalPath == cross.horizontalPath && hit.verticalPath == cross.verticalPath,
                "hovering a cross prefers the intersection over a single gutter"
            )
        } else {
            runner.expect(false, "hovering a cross prefers the intersection over a single gutter")
        }
        var uneven = gridBoard
        uneven = ReferenceBoardResize.resizing(board: uneven, gutter: cross.horizontalPath, to: CGPoint(x: 180, y: 250))
        uneven = ReferenceBoardResize.resizing(board: uneven, gutter: cross.verticalPath, to: CGPoint(x: 400, y: 140))
        let equalized = ReferenceBoardResize.equalizing(board: uneven, intersection: cross)
        if let horizontal = ReferenceBoardLayout.ratio(at: cross.horizontalPath, in: equalized.layout),
           let vertical = ReferenceBoardLayout.ratio(at: cross.verticalPath, in: equalized.layout) {
            runner.expect(abs(horizontal - 0.5) < 0.001 && abs(vertical - 0.5) < 0.001,
                          "double-clicking a cross restores equal splits on both axes")
        }
        let resized = ReferenceBoardResize.resizing(
            board: gridBoard, intersection: cross, to: CGPoint(x: cross.rect.midX + 36, y: cross.rect.midY - 24)
        )
        let frames = ReferenceBoardLayout.frames(for: resized)
        let values = ids.compactMap { frames[$0] }
        runner.expect(values.count == 4, "cross resize keeps every grid tile")
        for gutter in ReferenceBoardResize.gutters(for: resized) {
            runner.expect(abs((gutter.axis == .horizontal ? gutter.rect.width : gutter.rect.height) - 8) < 0.6,
                          "cross resize keeps uniform gutters")
        }
    }
}

func runReferenceBoardEdgeCaseTests(runner: inout LogicTestRunner) {
    let ids = (0..<8).map { _ in UUID() }
    let visible = CGRect(x: -1_440, y: -200, width: 1_440, height: 900)
    guard let layout = ReferenceBoardLayout.layoutNode(for: .grid, ids: Array(ids.prefix(4))) else {
        runner.expect(false, "edge-case tests need a four-window grid")
        return
    }
    var workspace = ReferenceBoardWorkspace()
    let board = ReferenceBoard(layout: layout, bounds: CGRect(x: -1_200, y: 40, width: 808, height: 508), gutter: 8)
    ReferenceBoardLayout.applying(board, to: &workspace)

    let moved = ReferenceBoardMove.moving(
        boardID: board.id, by: CGSize(width: -40, height: 30), workspace: workspace, visibleFrame: visible
    )
    if let next = moved.boards.first {
        runner.expect(next.bounds.minX < 0 && next.bounds.minY > 0, "group movement stays on a display with negative coordinates")
        let frames = ReferenceBoardLayout.frames(for: next)
        if let first = frames[ids[0]], let second = frames[ids[1]] {
            runner.expect(abs(second.minX - first.maxX - 8) < 0.6 || abs(second.minY - first.maxY - 8) < 0.6
                            || abs(first.minY - second.maxY - 8) < 0.6,
                          "moving a board on a secondary display preserves gutters")
        }
    }

    runner.expect(
        ReferenceBoardSnap.proposal(
            draggedID: ids[0],
            draggedFrame: workspace.frames[ids[0]] ?? .zero,
            workspace: workspace,
            visibleFrame: visible
        ) == nil,
        "a tile that already belongs to a board does not propose another snap"
    )

    if let eightLayout = ReferenceBoardLayout.layoutNode(for: .grid, ids: ids) {
        var full = ReferenceBoardWorkspace()
        let fullBoard = ReferenceBoard(
            layout: eightLayout, bounds: CGRect(x: -1_100, y: 20, width: 960, height: 640), gutter: 8
        )
        ReferenceBoardLayout.applying(fullBoard, to: &full)
        let extra = UUID()
        let incoming = CGRect(x: fullBoard.bounds.maxX + 6, y: fullBoard.bounds.minY, width: 160, height: 120)
        full.frames[extra] = incoming
        runner.expect(
            ReferenceBoardSnap.proposal(
                draggedID: extra, draggedFrame: incoming, workspace: full, visibleFrame: visible
            ) == nil,
            "an eight-tile board refuses a ninth snap"
        )
    }

    runner.expect(
        ReferenceBoardSnap.proposal(
            draggedID: ids[0],
            draggedFrame: CGRect(x: CGFloat.nan, y: 10, width: 100, height: 80),
            workspace: ReferenceBoardWorkspace(frames: [ids[0]: CGRect(x: 0, y: 0, width: 100, height: 80)]),
            visibleFrame: visible
        ) == nil,
        "non-finite drag frames never propose a snap"
    )

    var history = ReferenceBoardHistory()
    history.record(workspace)
    history.record(workspace)
    runner.expect(history.undoStack.count == 1, "recording the same workspace twice does not duplicate undo history")
    history.limit = 2
    history.record(moved)
    let third = ReferenceBoardMove.moving(
        boardID: board.id, by: CGSize(width: 10, height: 0), workspace: moved, visibleFrame: visible
    )
    history.record(third)
    runner.expect(history.undoStack.count == 2, "undo history respects its limit")

    let detached = ReferenceBoardDetach.detaching(
        ids[0], from: workspace, detachedFrame: CGRect(x: -200, y: 80, width: 180, height: 120), visibleFrame: visible
    )
    runner.expect(detached.boards.first?.tileIDs.count == 3, "detaching one tile from a 2x2 board reflows the remaining three")
    if let remaining = detached.boards.first {
        let frames = Array(ReferenceBoardLayout.frames(for: remaining).values)
        runner.expect(frames.allSatisfy { $0.width >= 80 && $0.height >= 80 },
                      "reflow after detach keeps usable tile sizes")
    }

    if let pair = ReferenceBoardLayout.layoutNode(for: .sideBySide, ids: Array(ids.prefix(2))) {
        var pairBoard = ReferenceBoard(layout: pair, bounds: CGRect(x: 0, y: 0, width: 408, height: 200), gutter: 8)
        if let gutter = ReferenceBoardResize.gutters(for: pairBoard).first {
            pairBoard = ReferenceBoardResize.resizing(board: pairBoard, gutter: gutter.path, to: CGPoint(x: 4, y: 100))
            let frames = ReferenceBoardLayout.frames(for: pairBoard)
            runner.expect(frames.values.allSatisfy { $0.width >= 80 - 0.6 },
                          "an aggressive gutter drag still respects the minimum tile size")
        }
        var pairWorkspace = ReferenceBoardWorkspace()
        ReferenceBoardLayout.applying(pairBoard, to: &pairWorkspace)
        let leftover = ReferenceBoardDetach.detaching(
            ids[0], from: pairWorkspace, detachedFrame: CGRect(x: 40, y: 40, width: 160, height: 120), visibleFrame: CGRect(x: 0, y: 0, width: 800, height: 600)
        )
        runner.expect(leftover.boards.isEmpty, "detaching from a two-window board dissolves the board")
        runner.expect(leftover.board(containing: ids[1]) == nil, "the remaining window becomes independent")
    }

    let cropped = ReferenceBoardTile(id: ids[0], frame: CGRect(x: 10, y: 10, width: 120, height: 200), aspect: CGSize(width: 3, height: 5))
    let frozen = ReferenceBoardTile(id: ids[1], frame: CGRect(x: 150, y: 20, width: 220, height: 140), aspect: CGSize(width: 16, height: 9))
    let live = ReferenceBoardTile(id: ids[2], frame: CGRect(x: 40, y: 240, width: 180, height: 180), aspect: CGSize(width: 1, height: 1))
    let mixed = ReferenceBoardLayout.preset(.group, tiles: [cropped, frozen, live], in: CGRect(x: 0, y: 0, width: 1_200, height: 800))
    runner.expect(mixed?.tileIDs.count == 3, "cropped, frozen and live references can share one board preset")
    if let mixed {
        let frames = ReferenceBoardLayout.frames(for: mixed)
        runner.expect(frames.values.allSatisfy { mixed.bounds.insetBy(dx: -0.5, dy: -0.5).contains($0) },
                      "mixed-aspect tiles stay inside the board bounds")
    }
}

func runReferenceBoardDetachAndHistoryTests(runner: inout LogicTestRunner) {
    let ids = (0..<3).map { _ in UUID() }
    let visible = CGRect(x: 0, y: 0, width: 1_200, height: 800)
    guard let layout = ReferenceBoardLayout.layoutNode(for: .mainAndStack, ids: ids) else {
        runner.expect(false, "detach tests need a three-window layout")
        return
    }
    var board = ReferenceBoard(layout: layout, bounds: CGRect(x: 80, y: 80, width: 640, height: 360), gutter: 8)
    var workspace = ReferenceBoardWorkspace()
    ReferenceBoardLayout.applying(board, to: &workspace)
    let start = workspace

    workspace = ReferenceBoardMove.moving(
        boardID: board.id, by: CGSize(width: 40, height: -20), workspace: workspace, visibleFrame: visible
    )
    if let moved = workspace.boards.first {
        runner.expect(abs(moved.bounds.minX - 120) < 0.6 && abs(moved.bounds.minY - 60) < 0.6,
                      "moving a board translates its bounds")
        let frames = ReferenceBoardLayout.frames(for: moved)
        if let a = frames[ids[0]] {
            runner.expect(abs((workspace.frames[ids[1]]?.minX ?? 0) - (workspace.frames[ids[0]]?.maxX ?? 0) - 8) < 0.6,
                          "group movement preserves internal gutters")
            runner.expect(abs(a.width - (start.frames[ids[0]]?.width ?? 0)) < 0.6, "group movement preserves tile sizes")
        }
        board = moved
    }

    let pulled = CGRect(x: 900, y: 500, width: 160, height: 120)
    runner.expect(
        ReferenceBoardDetach.shouldDetach(
            draggedFrame: pulled, boardBounds: board.bounds, translation: CGSize(width: 80, height: 40), tearsOff: true
        ),
        "tearing a tile past the detach threshold and outside the board detaches it"
    )
    runner.expect(
        !ReferenceBoardDetach.shouldDetach(
            draggedFrame: pulled,
            boardBounds: board.bounds,
            translation: CGSize(width: 80, height: 40),
            tearsOff: false
        ),
        "moving a board together never detaches just because the group travelled far"
    )
    runner.expect(
        !ReferenceBoardDetach.shouldDetach(
            draggedFrame: board.bounds.insetBy(dx: 40, dy: 40),
            boardBounds: board.bounds,
            translation: CGSize(width: 12, height: 4),
            tearsOff: true
        ),
        "a short tear-off drag inside the board keeps the group together"
    )
    runner.expect(
        !ReferenceBoardDetach.shouldDetachAfterClamp(
            pointer: CGPoint(x: board.bounds.midX, y: board.bounds.midY),
            movedBoardBounds: board.bounds,
            translation: CGSize(width: 120, height: 0)
        ),
        "a long group move keeps the pointer inside the board that followed it"
    )
    runner.expect(
        ReferenceBoardDetach.shouldDetachAfterClamp(
            pointer: CGPoint(x: board.bounds.maxX + 80, y: board.bounds.midY),
            movedBoardBounds: board.bounds,
            translation: CGSize(width: 120, height: 0)
        ),
        "pulling past a board clamped to the display edge detaches the tile"
    )

    let detached = ReferenceBoardDetach.detaching(
        ids[0], from: workspace, detachedFrame: pulled, visibleFrame: visible
    )
    runner.expect(detached.board(containing: ids[0]) == nil, "the detached window leaves the board")
    runner.expect(detached.boards.first?.tileIDs.count == 2, "the remaining windows reflow into a two-window board")
    runner.expect(ReferenceBoardGeometry.nearlyEqual(detached.frames[ids[0]] ?? .zero, pulled, tolerance: 1),
                  "the detached window keeps the frame where the drag ended")

    var history = ReferenceBoardHistory()
    history.record(start)
    runner.expect(history.canUndo, "recording a workspace enables undo")
    if let restored = history.undo(current: detached) {
        runner.expect(restored == start, "undo restores the board snapshot from before the change")
        runner.expect(history.canRedo, "undo makes redo available")
        if let redone = history.redo(current: restored) {
            runner.expect(redone == detached, "redo reapplies the later workspace")
        }
    }

    history.removeAll()
    runner.expect(!history.canUndo && !history.canRedo, "clearing history drops undo and redo")

    let tiles = ids.enumerated().map { index, id in
        ReferenceBoardTile(id: id, frame: CGRect(x: CGFloat(index) * 30, y: 40, width: 200, height: 120))
    }
    let grouped = ReferenceBoardLayout.preset(.group, tiles: tiles, in: visible)
    runner.expect(grouped?.tileIDs.count == 3, "the group preset builds a board from current references")
    runner.expect(ReferenceBoardLayout.preset(.grid, tiles: Array(tiles.prefix(1)), in: visible) == nil,
                  "presets refuse a single reference")

    let huge = ReferenceBoard(
        layout: layout,
        bounds: CGRect(x: -40, y: -20, width: 2_000, height: 1_400),
        gutter: 8
    )
    let fitted = ReferenceBoardLayout.fitted(huge, in: visible)
    runner.expect(fitted.bounds.width <= visible.width && fitted.bounds.height <= visible.height,
                  "an oversized board shrinks to the display")
    runner.expect(visible.contains(fitted.bounds) || visible.insetBy(dx: -0.5, dy: -0.5).contains(fitted.bounds),
                  "a fitted board stays inside the visible frame")
}

func runReferenceBoardPresentationTests(runner: inout LogicTestRunner) {
    let first = UUID()
    let second = UUID()
    let third = UUID()
    let visible = CGRect(x: 0, y: 0, width: 1_400, height: 900)
    let left = CGRect(x: 80, y: 420, width: 332, height: 190)
    let right = CGRect(x: 420, y: 420, width: 332, height: 190)
    var workspace = ReferenceBoardWorkspace(
        frames: [first: left, second: right],
        aspects: [
            first: CGSize(width: 332, height: 190),
            second: CGSize(width: 332, height: 190)
        ]
    )
    guard let pair = ReferenceBoardSnap.proposal(
        draggedID: second, draggedFrame: right, workspace: workspace, visibleFrame: visible
    ) else {
        runner.expect(false, "two cropped references should snap into a 2-up board")
        return
    }
    workspace = ReferenceBoardSnap.commit(pair, workspace: workspace, visibleFrame: visible)
    guard let pairBoard = workspace.boards.first else {
        runner.expect(false, "the first snap should create a board")
        return
    }

    let below = CGRect(x: pairBoard.bounds.minX, y: pairBoard.bounds.minY - 198, width: 332, height: 190)
    workspace.frames[third] = below
    workspace.aspects[third] = CGSize(width: 332, height: 190)
    guard let stacked = ReferenceBoardSnap.proposal(
        draggedID: third, draggedFrame: below, workspace: workspace, visibleFrame: visible
    ) else {
        runner.expect(false, "a third cropped reference should snap below the 2-up board")
        return
    }
    workspace = ReferenceBoardSnap.commit(stacked, workspace: workspace, visibleFrame: visible)
    guard let board = workspace.boards.first,
          let topLeft = workspace.frames[first],
          let topRight = workspace.frames[second],
          let bottom = workspace.frames[third] else {
        runner.expect(false, "the 2+1 snap should produce three tile frames")
        return
    }
    runner.expect(board.tileIDs.count == 3, "snapping the third reference builds a 2+1 board")
    runner.expect(bottom.width > left.width + 40, "the bottom tile becomes wider than its original crop")
    runner.expect(abs(topLeft.minY - topRight.minY) < 0.6 && abs(topLeft.height - topRight.height) < 0.6,
                  "the top row stays aligned after the 2+1 snap")
    runner.expect(bottom.maxY + 8 <= min(topLeft.minY, topRight.minY) + 0.6,
                  "the bottom tile stays below the top row with the board gutter")

    let fitted = CaptureReferenceGeometry.aspectFit(
        imageSize: CGSize(width: 332, height: 190),
        in: bottom
    )
    runner.expect(abs(fitted.midX - bottom.midX) < 0.6 && abs(fitted.midY - bottom.midY) < 0.6,
                  "a wider board cell keeps the cropped picture centered")
    runner.expect(fitted.minX > bottom.minX + 1 && fitted.maxX < bottom.maxX - 1,
                  "letterboxing a wide board cell leaves matching bars on both sides")
    runner.expect(bottom.contains(fitted), "the fitted picture stays inside the board cell")

    guard let gutter = ReferenceBoardResize.gutters(for: board).first(where: { $0.axis == .horizontal }) else {
        runner.expect(false, "the 2+1 board should expose the top-row vertical gutter")
        return
    }
    var resized = ReferenceBoardResize.resizing(
        board: board, gutter: gutter.path, to: CGPoint(x: gutter.rect.midX - 48, y: gutter.rect.midY)
    )
    let afterLeft = ReferenceBoardLayout.frames(for: resized)
    if let nextLeft = afterLeft[first], let nextRight = afterLeft[second], let nextBottom = afterLeft[third] {
        runner.expect(abs(nextLeft.minY - nextRight.minY) < 0.6 && abs(nextLeft.height - nextRight.height) < 0.6,
                      "dragging the top-row gutter left keeps both top tiles on the same baseline")
        runner.expect(abs(nextLeft.maxY - nextRight.maxY) < 0.6, "the top tiles keep the same top edge")
        runner.expect(!nextLeft.intersects(nextRight), "the top tiles do not overlap after a horizontal gutter drag")
        runner.expect(abs(nextBottom.minY - bottom.minY) < 0.6 && abs(nextBottom.height - bottom.height) < 0.6,
                      "a horizontal top-row resize does not move the bottom tile vertically")
        runner.expect(nextLeft.width < topLeft.width && nextRight.width > topRight.width,
                      "dragging the gutter left shrinks the top-left tile and grows the top-right tile")
    } else {
        runner.expect(false, "horizontal gutter resize should keep all three tile frames")
    }

    resized = ReferenceBoardResize.resizing(
        board: resized, gutter: gutter.path, to: CGPoint(x: gutter.rect.midX + 64, y: gutter.rect.midY)
    )
    let afterRight = ReferenceBoardLayout.frames(for: resized)
    if let nextLeft = afterRight[first], let nextRight = afterRight[second] {
        runner.expect(abs(nextLeft.minY - nextRight.minY) < 0.6 && abs(nextLeft.height - topLeft.height) < 0.6,
                      "dragging the top-row gutter right still keeps the top tiles aligned")
        runner.expect(!nextLeft.intersects(nextRight), "the top tiles stay separated by the gutter")
    }
}
