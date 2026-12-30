import CoreGraphics
import Foundation
import FuwaCore

func runReferenceBoardLayoutTests(runner: inout LogicTestRunner) {
    let ids = (0..<4).map { _ in UUID() }
    let visible = CGRect(x: 0, y: 0, width: 1_440, height: 900)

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
        if let a = frames[ids[0]], let b = frames[ids[1]] {
            runner.expect(abs((workspace.frames[ids[1]]?.minX ?? 0) - (workspace.frames[ids[0]]?.maxX ?? 0) - 8) < 0.6,
                          "group movement preserves internal gutters")
            runner.expect(abs(a.width - (start.frames[ids[0]]?.width ?? 0)) < 0.6, "group movement preserves tile sizes")
            _ = b
        }
        board = moved
    }

    let pulled = CGRect(x: 900, y: 500, width: 160, height: 120)
    runner.expect(
        ReferenceBoardDetach.shouldDetach(
            draggedFrame: pulled, boardBounds: board.bounds, translation: CGSize(width: 80, height: 40)
        ),
        "dragging a tile past the detach threshold and outside the board detaches it"
    )
    runner.expect(
        !ReferenceBoardDetach.shouldDetach(
            draggedFrame: board.bounds.insetBy(dx: 40, dy: 40),
            boardBounds: board.bounds,
            translation: CGSize(width: 12, height: 4)
        ),
        "a short drag inside the board keeps the group together"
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
