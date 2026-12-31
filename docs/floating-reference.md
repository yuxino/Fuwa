# Fuwa user guide · 窗口置顶使用指南

[English](#english) · [中文](#中文)

## English

### Pin a window

Open Terminal, press `⌥⌘P` (Option–Command–P) and switch back to your editor. The terminal output stays in view. To keep just the last few lines, click the pinned window’s title in Fuwa. Choose **Picture → Choose Area** and draw around the output. Drag the resulting reference beside your code.

- **First use.** Allow Screen Recording in **Getting Started**. The question mark and gear at the top right of Fuwa open **Getting Started** (`⌘/`) and **Settings** (`⌘,`). If you previously declined, open Fuwa’s **Settings** and follow the Screen Recording link to System Settings. Fuwa needs no Accessibility permission.
- **Pick a window.** Open **Fuwa → Choose a Window** from the menu bar. In Fuwa’s main window, use `⌘1` to return to the pins list and `⌘O` to open the picker. Type an app name or window title, use ↑ and ↓ to move between available results and press Return to pin. Already pinned windows are skipped. Press `⌘R` to refresh or Esc to cancel. You can also start **Select Region** here.
- **Remove a pin.** Point at a visible pin and press `⌥⌘P`. Away from a pin, the shortcut toggles the active window. You can also unpin from Fuwa’s list or menu bar. The original window stays open. Turning off **Always on Top** keeps the view in the list and lets other windows cover it.
- **Change shortcuts.** In **Settings** (`⌘,`), assign separate shortcuts for pinning, region selection and hiding. Include Command, Control or Option with a key. If a shortcut is unavailable, use the menu bar while you choose a different combination.

### Follow a window, crop it or watch a fixed area

Click a window title in Fuwa’s list, or choose **Show Floating Controls** from the window’s menu bar submenu. Windows and screen regions share a limit of 8 pins.

| What you need | What to do |
| --- | --- |
| Click a window behind the picture | Leave **Picture → Follow Original** on. The picture follows the source window’s position and size. Clicks pass through it to whatever is underneath. |
| Keep an image beside your canvas | In the row for your window, click **Reference Window** (the picture-in-picture button). The same command is in the window’s menu bar submenu. Drag the picture to move it. Drag its lower-right corner to resize it. Double-click an unlocked window reference to bring the source app forward. If the app has several windows, it chooses which one appears. |
| Draw over a reference | Lower the opacity, then click the lock in Fuwa’s list or select **Visibility → Lock & pass clicks through**. Clicks reach the app underneath. Unlock the view from the list or menu bar to drag it or use the hover toolbar again. |
| Keep the table in a document visible | Choose **Picture → Choose Area**, then drag across the live picture. The selection is relative to the source window and opens as a reference. Esc cancels. **Use Full Window** removes the crop. Switching back to **Follow Original** also removes it. |
| Watch part of a display | Press `⇧⌘R` (Shift–Command–R) and drag on one display. Release the mouse button and use the arrow keys to move the box one point at a time. Press Return to pin or Esc to cancel. Moving the reference leaves the selected screen coordinates unchanged. |
| Watch a whole display | Press `⇧⌘R`, move the pointer to the display you want and press `⌘A`. Check the selection, then press Return. Esc cancels. |

The quick switch between a reference and Follow Original is available for uncropped windows. For a crop, use the **Picture** controls to restore the full window.

`⌘A` and the arrow keys apply only while the selection overlay is open. Check for private content before confirming, especially on a whole display. Other windows that move into the area can appear in your pin. A screen region has no single source app. It cannot follow a window or be cropped again. If its display disconnects, the source becomes unavailable. Pin a new region on an available display.

### Position, pause and hide references

- **Size and placement.** Right-click an unlocked reference to choose a size, or set **Visibility → Scale** from 40–200%, subject to available space. **More Actions → Arrange References** places references in a corner of each display without moving the original windows or changing pauses or visibility.
- **Reference boards.** Drag an unlocked reference near another reference or an existing board to see a snap preview, then release to join them with even gutters. Drag a gutter to resize every tile that shares that edge; drag a T or cross intersection to change both directions. Double-click a gutter or intersection to restore equal splits. Drag a grouped reference to move the whole board. Hold Option and pull a tile past the detach threshold to take that tile out. **Reference Boards** in the menu bar, or `⌥⌘G`, groups the current references. Undo with `⌘Z` after a board change.
- **Hover controls.** Move the pointer over an unlocked reference for playback and quick settings. A narrow toolbar has fewer buttons. Open the full controls for frame rate, opacity (20–100%), corner radius (0–24 pt), Spaces and always-on-top. Hovering temporarily restores full opacity. **Enlarge on hover** adds a click-through preview if there is room beside the reference.
- **Pause.** Hold the current frame while a tutorial continues in the source app. Resume to see the current picture. Locking a live reference lets clicks through while the picture keeps updating. If pause or crop is unavailable after restoring a view or changing its crop, wait for a fresh frame. To change a crop, the picture must be live and visible.
- **Hide.** Press `⌥⇧⌘P` to hide all pictures. Press it again to bring them back. Capture stops for hidden live pictures. Paused pictures stay paused. Adding a pin normally reveals the group. In **Settings**, optionally enable **Hold ⌃⌥ to hide pictures**. Hold Control and Option alone, then release either to return to the previous visibility.
- **Choose where pictures appear.** Use **Visibility** to choose all Spaces or the current Space. You can limit a picture to times when a particular app is active. The rule still applies when you show the group. Opening Fuwa’s controls keeps the previous working app’s rule in effect.

### If a picture looks wrong

- **Blurry text.** Resume the picture and check **Picture Quality**. Each pin starts at 100%. Lowering it reduces memory use and can blur small text.
- **Little or no movement.** **Performance** offers 1, 5, 15, 30 and 60 fps. Fuwa remembers the chosen rate for the source app. By default, about 15 seconds without a significant sampled change reduces capture to 1 fps. Movement restores the selected rate. The optional **Picture unchanged** label reports image changes only. Check the original app for task progress.
- **Minimized window.** Restore the same window. A live view usually resumes when the app starts sending frames again. If you paused the view yourself, click **Resume**.
- **Source closed.** Fuwa keeps the last available frame. It won’t pick a replacement by title. Reopen the document, show the pin if it’s hidden and click **Change Source** in its row. Check the preview, then click the window or select it with ↑ and ↓ and press Return. The reference stays in place and the crop covers the same relative area of the new window. **Follow Original** tracks the new window. Screen regions don’t support this option. Protected content may be blank.
- **Pictures disappeared.** Check whether pictures are hidden or restricted to another app or Space. Fuwa clears captured content when you lock your Mac, put it to sleep, switch users or quit Fuwa. It also clears pictures when it detects revoked Screen Recording access. Pin again when you return.

[Installation and updates](../README.md#install-and-use) · [Privacy](privacy.md)

## 中文

### 置顶一个窗口

打开终端，按 `⌥⌘P`（Option + Command + P），切回编辑器时仍能看到终端输出。只想留最后几行？在 Fuwa 里点终端窗口的标题，选「画面 → 裁剪画面」，框出日志区域，再把参考窗拖到代码旁边。

- **首次使用**。在「使用指南」里允许「屏幕录制」。主窗口右上角的问号和齿轮分别打开「使用指南」（`⌘/`）和「设置」（`⌘,`）。如果之前拒绝过，在 Fuwa 的「设置」里找到「屏幕录制」，按提示前往系统设置开启。无需授予「辅助功能」权限。
- **选择窗口**。点菜单栏里的 Fuwa →「选择窗口」。在 Fuwa 主窗口中，也可以按 `⌘1` 回到置顶列表，再按 `⌘O` 选窗。输入应用名或窗口标题。用 ↑ 和 ↓ 在可选结果间移动，按回车置顶。已置顶的窗口会自动跳过。按 `⌘R` 刷新，按 Esc 取消。也可以在这里选「置顶屏幕区域」。
- **取消置顶**。将指针移到浮窗上，按 `⌥⌘P`。指针在其他位置时，这组快捷键会置顶或取消置顶当前窗口。也可以在置顶列表或菜单栏里取消置顶。原窗口会保持打开。若只想让其他窗口盖住浮窗，关闭「始终置顶」即可，浮窗会留在列表里。
- **更改快捷键**。在「设置」（`⌘,`）里分别为置顶窗口、置顶屏幕区域和隐藏浮窗指定快捷键。按键组合至少要包含 Command、Control 或 Option 中的一个。遇到冲突时，可先用菜单栏操作，再换一组按键。

### 跟随原窗口、裁剪画面，还是置顶屏幕区域？

在置顶列表里点窗口标题打开控制面板，也可以在菜单栏对应窗口的子菜单里选「显示浮窗控制面板」。窗口和屏幕区域合计最多置顶 8 个。

| 想做什么 | 怎么操作 |
| --- | --- |
| 继续点击画面下方的窗口 | 保留默认的「画面 → 跟随原窗口」。画面随原窗口移动和缩放，点击会穿透到下方。 |
| 把参考图放到画板边上 | 点置顶列表中对应窗口那一行的画中画按钮「独立参考窗」。菜单栏对应窗口的子菜单里也有此选项。拖动画面移动，拖右下角缩放。参考窗未锁定时，双击可回到来源应用。应用有多个窗口时，由它决定显示哪一个。 |
| 在参考图下方临摹 | 调低不透明度，点置顶列表中的锁，或勾选「显示 → 锁定并允许点击穿透」。现在可以直接在下面的应用里画图。要拖动参考窗或使用悬停工具栏，在列表或菜单栏中解锁。 |
| 只看文档中的表格 | 选「画面 → 裁剪画面」，在实时画面上拖出选框。选区相对于原窗口定位，裁剪后自动切为独立参考窗。按 Esc 取消选择。「显示完整窗口」和切回「跟随原窗口」都会移除裁剪。 |
| 只看屏幕上的一块区域 | 按 `⇧⌘R`（Shift + Command + R），在一块显示器上拖选。松开后可用方向键微调位置，每次移动 1 点。回车确认，Esc 取消。移动参考窗不会改变选区的位置。 |
| 查看整块屏幕 | 按 `⇧⌘R`，把指针移到目标显示器上，按 `⌘A` 选中整屏，检查后再按回车确认。按 Esc 取消。 |

画中画按钮只用于未裁剪的窗口。裁剪后如需切回跟随模式，可在「画面」中恢复完整窗口。

`⌘A` 和方向键只在框选时用于选择整屏和微调位置。其他窗口进入选区时，也可能出现在画面里。确认前请检查是否有私人内容，尤其是选中整屏时。屏幕区域没有唯一对应的应用，不能跟随某个窗口或再次裁剪。断开对应的显示器后，来源会变为不可用。可在其他显示器上重新框选。

### 摆放、暂停和隐藏参考窗

- **大小和位置**。未锁定时，右键选择参考窗大小，也可在「显示 → 缩放」中设为 40–200%，实际大小受屏幕可用空间限制。「更多操作 → 整理参考窗」会把参考窗排到各自屏幕的指定角落，保留暂停和隐藏状态，原窗口也留在原位。
- **参考板**。把未锁定的参考窗拖到另一个参考窗或已有参考板附近，会出现吸附预览，松开后以均匀缝隙连成一块板。拖动缝隙可同时调整共用这条边的画面；拖动 T 形或十字交叉处可同时改变两个方向。双击缝隙或交叉处可恢复等分。拖动已组合的参考窗会移动整块板。按住 Option 并把其中一块拉过分离阈值，可只取出这一块。菜单栏「参考板」或 `⌥⌘G` 可组合当前参考窗。参考板更改后可用 `⌘Z` 撤销。
- **悬停工具栏**。指针移入未锁定的参考窗后可暂停画面或调整常用选项。空间狭窄时工具栏会收起部分按钮。打开完整控制面板可设置帧率、不透明度（20–100%）、圆角（0–24 pt）、空间范围和始终置顶。指针移入时，画面暂时恢复完全不透明。启用「悬停时放大预览」后，旁边有空间就会显示放大画面，点击可以穿透预览。
- **暂停画面**。例如，跟着教程操作时，可以把浮窗停在某一步，原应用继续播放。点「恢复实时画面」即可看到当前画面。锁定实时参考窗可以让点击穿透，画面仍会更新。刚恢复显示或刚更改裁剪时，需等新画面出现才能暂停或重新裁剪。裁剪前请先显示浮窗并恢复实时画面。
- **临时隐藏**。按 `⌥⇧⌘P` 隐藏全部浮窗，再按一次恢复。隐藏时停止实时捕捉，已暂停的画面保留暂停状态。新增置顶项通常会重新显示整组画面。也可在「设置」中启用「按住 ⌃⌥ 暂时隐藏浮窗」。只按住 Control 和 Option，松开任意一个就会恢复原来的显示状态。
- **限制显示范围**。在「显示」里选所有空间或当前空间，也可指定只在某个应用位于前台时显示。选择「显示全部浮窗」后，仍按指定应用决定是否显示。打开 Fuwa 控制面板时，仍按刚才使用的应用判断。

### 画面异常时怎么排查？

- **文字模糊**。先恢复实时画面，再检查「画面清晰度」。每个新浮窗默认使用 100%。调低可以减少内存占用，小字可能会变模糊。
- **画面很少更新**。「性能」提供每秒 1、5、15、30 或 60 帧，Fuwa 会记住同一来源应用的帧率。默认情况下，约 15 秒没检测到明显变化时，帧率降到每秒 1 帧。画面变化后恢复设定值。可选的「画面未变化」提示只反映画面变化，任务进度请到原应用确认。
- **窗口最小化**。还原同一窗口后，只要原应用继续更新画面，浮窗通常就会自动恢复。若你之前手动暂停过，请点「恢复实时画面」。
- **来源已关闭**。Fuwa 会保留最后一帧，不会自动切换到同名窗口。重新打开文档，在原浮窗那一行点「更换来源」。若浮窗已隐藏，请先显示。核对缩略图后，点击目标窗口，或用 ↑ ↓ 选择并按回车确认。独立参考窗会留在原位，裁剪范围按新窗口的大小成比例调整。跟随模式下，浮窗会跟随新窗口。屏幕区域不支持更换来源。受保护的内容可能无法显示。
- **画面消失**。检查是否隐藏了全部浮窗，或为浮窗指定了其他应用或空间。锁屏、睡眠、切换用户、退出 Fuwa 或检测到录屏权限被撤销时，Fuwa 会清除画面。回来后请重新置顶。

[安装与更新](readme/zh-CN.md#安装与使用) · [隐私说明](privacy.md#中文)
