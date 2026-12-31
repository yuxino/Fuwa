# Changelog

All notable changes to Fuwa will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.6.0] - 2026-12-31

### English

- Added Magnetic Live Reference Boards. Drag a floating Reference Window near another reference window or an existing board to snap them together with uniform 8 pt gutters and subtle preview chrome.
- Drag shared gutters to resize adjacent tiles in unison, drag T- or cross-intersections to resize both axes simultaneously, and double-click a gutter to equalize the split.
- Move a snapped board together, drag a tile past the detach threshold to separate it cleanly, press `⌘Z` to undo board changes, or use `⌥⌘G` and menu presets (Side-by-Side, 1+2, 2+1, Grid) to arrange reference windows instantly.
- Keeps cropped, frozen, and live reference windows centered on a clean dark canvas when resized to wide cells, suppresses hover toolbars during active drag or resize, and requires zero new permissions (Screen Recording only).
- Requires macOS 14 or later. In 1.5.3, choose Settings → Check for Updates, or install the universal DMG. The local signing certificate is unchanged. There is no Apple Developer ID signature or Apple notarization.
- Both architectures were built. On Apple silicon with macOS 27.3.1, we verified logic tests and native interactive magnetic snapping (2-up and 2+1 boards), linked vertical gutter and 2D T-intersection resizing, double-click equalization, drag-to-detach, dark canvas letterboxing, and hover toolbar suppression. We did not test on Intel hardware, a fresh permission prompt, or an upgrade from the public feed.

### 中文

- 新增「实时参考拼板」功能。将悬浮参考窗拖近另一个参考窗或已有拼板时，会显示克制的吸附预览并按统一 8 pt 间距磁吸成组。
- 拖动相邻窗口间的缝隙可联动调整两边比例，拖动 T 形或十字交点可同时调整横纵比例，双击缝隙可一键还原均分。
- 支持整组拖动、拖出阈值顺滑拆组、`⌘Z` 撤销拼板操作，以及通过 `⌥⌘G` 或菜单快捷版式（并排、1+2、2+1、网格）一键排列参考窗。
- 宽格子中实时与冻结画面按比例居中配深色画布，拖拽与缩放期间自动收起悬浮工具条；全程零新增权限，仍仅需屏幕录制权限。
- 需要 macOS 14 或更高版本。在 1.5.3 中点「设置 → 检查更新」，也可以安装通用 DMG。沿用原有本地签名证书，未使用 Apple Developer ID 签名，未经过 Apple 公证。
- 两种架构均已构建。在运行 macOS 27.3.1 的 Apple 芯片 Mac 上，实测通过了逻辑测试与真机磁吸拼板（2 窗并排与 2+1 布局）、缝隙联动缩放、T 形交点双向缩放、双击均分、拖出拆组、宽格深色画布居中及拖动时隐藏悬浮工具条。本次未实测 Intel 真机、首次授权弹窗或从公开更新源在线升级。

## [1.5.3] - 2026-12-26

### English

- Fixed a case where minimizing a window or switching Spaces marked it as closed. Fuwa keeps tracking the same window and shows the next frame it receives. Some apps pause updates while minimized.
- Closed a document? Reopen it and choose **Change Source** on the original pin in the list or menu bar. Pick the window from its preview. A Reference Window keeps its placement and relative crop. Fuwa keeps the previous picture until a new frame arrives and never reconnects by title alone.
- Pins with the same title in one app now have matching numbers in the list, menu bar and accessibility labels.
- Requires macOS 14 or later. In 1.5.2, choose Settings → Check for Updates, or install the universal DMG. The local signing certificate is unchanged. There is no Apple Developer ID signature or Apple notarization.
- Both architectures were built. On Apple silicon with macOS 27.0.1, we tested two same-named windows, minimize and restore, full-screen Spaces, pause, hiding, source replacement and a 1.5.2 → 1.5.3 upgrade in an isolated signed copy with existing screen recording access and a local signed feed. We simulated a missing first frame and the sleep callback. We did not test on Intel hardware, a fresh permission prompt or an upgrade from the public feed.

### 中文

- 修复了最小化窗口或切换桌面时，浮窗偶尔误报「来源已关闭」的问题。Fuwa 会继续跟踪原窗口，收到下一帧就更新。有些应用在最小化期间会暂停刷新。
- 关掉文档后，重新打开它，在主列表或菜单栏找到原来的置顶项，点「更换来源」，对照预览选中窗口。独立参考窗会保留位置和相对裁剪范围。新画面到来前，上一帧会留在原处。Fuwa 不会只凭标题自动接到同名窗口。
- 同一个应用里有多个同名窗口时，主列表、菜单栏和辅助功能标签会显示一致的编号。
- 需要 macOS 14 或更高版本。在 1.5.2 中点「设置 → 检查更新」，也可以安装通用 DMG。沿用原有本地签名证书，未使用 Apple Developer ID 签名，未经过 Apple 公证。
- 两种架构均已构建。在运行 macOS 27.0.1 的 Apple 芯片 Mac 上，用已有录屏授权的独立签名副本实测了两个同名窗口、最小化还原、全屏桌面切换、暂停、隐藏和更换来源，并通过本地签名更新源完成了 1.5.2 → 1.5.3 升级。首帧超时和睡眠回调通过模拟验证。本次未实测 Intel 真机、首次授权弹窗或从公开更新源在线升级。

## [1.5.2] - 2026-12-25

### English

- After macOS refuses screen capture, Fuwa stops pending captures and clears previews and pinned images. Refreshing the window list no longer discards a refusal that arrives late.
- Try pinning again from the main window, menu bar or a shortcut and Fuwa shows the permission controls at the top of Settings. Click Open Settings there to go to macOS System Settings.
- Fuwa now remembers when it has seen access granted, even if you enabled it outside the app. If you revoke access while Fuwa is closed, it can guide you back without requesting access again. It cannot recover permission history that older versions never recorded.
- Requires macOS 14 or later. In 1.5.1, choose Settings → Check for Updates, or install the universal DMG. The local signing certificate is unchanged. There is no Apple Developer ID signature or Apple notarization.
- On an Apple silicon Mac running macOS 27.0.1, we tested a real permission refusal and relaunch, then checked capture, pause and resume in a separate authorized test copy. We tested the 1.5.1 → 1.5.2 upgrade with a signed local feed and isolated app identity. Sleep was simulated. Hands-on testing did not cover Intel hardware or a live upgrade from the public feed.

### 中文

- macOS 拒绝屏幕录制后，Fuwa 会停止排队中的捕捉任务，清除缩略图和置顶画面。即使在刷新窗口列表后才收到拒绝结果，Fuwa 也会停止捕捉。
- 从主窗口、菜单栏或快捷键再次置顶时，Fuwa 会在设置顶部显示权限入口。点「打开系统设置」即可前往 macOS 恢复权限。
- 即使你直接在系统设置里授权，Fuwa 检测到授权后也会记住。之后如果在 Fuwa 退出期间撤销权限，下次置顶时就会看到恢复指引，不会重新申请。旧版本未记录的授权历史无法补回。
- 需要 macOS 14 或更高版本。在 1.5.1 中点「设置 → 检查更新」，也可以安装通用 DMG。沿用原有本地签名证书，未使用 Apple Developer ID 签名，未经过 Apple 公证。
- 在运行 macOS 27.0.1 的 Apple 芯片 Mac 上实测了拒绝系统权限和重启，另用已授权的独立测试版验证了置顶、暂停和恢复。1.5.1 → 1.5.2 升级使用独立应用标识和本地签名更新源。睡眠场景通过模拟验证。手动测试未覆盖 Intel 真机和从公开更新源在线升级。

## [1.5.1] - 2026-12-25

### English

- Keep a terminal log in view while you edit. Press ⌥⌘P in Terminal, then choose Reference Window in Fuwa to move the picture on its own. Lock it to click through to the editor. Unlock it from the list or menu bar.
- Fuwa now fits a single pin in a compact window and grows with your list. You can resize it yourself. The new icon, first-run guide, settings and controls share the same design in seven languages.
- Press ⌘O in the pin list to find a window by title or app. Use ↑ and ↓ to choose, Return to pin, ⌘R to refresh and Esc to cancel. Already pinned windows are skipped.
- Press ⇧⌘R to select a screen region. Nudge the selection with the arrow keys or press ⌘A for the display under the pointer. Press Return to confirm. Anything covering the selected area can appear in the picture.
- Switching to region selection closes the window picker. Locking the Mac, putting it to sleep or switching users invalidates queued capture requests. Paused and locked states remain visible when you hide the pictures.
- Fuwa loads source app icons in the background. If the macOS icon service stops responding, you can still choose windows and manage your pins.
- Requires macOS 14 or later. To update from 1.4.4, choose Settings → Check for Updates or install the universal DMG. Fuwa uses the same local signing certificate as 1.4.4. It has no Apple Developer ID signature or Apple notarization.
- During development, we ran automated checks and tested window and region pinning on an Apple silicon Mac running macOS 27.0.1 with a virtual second display. Hands-on testing did not cover Intel Macs, a physical second display, first-time permission prompts or a real lock or sleep cycle. A live update from 1.4.4 requires the published update feed.

### 中文

- 写代码时，给终端日志留一角。在终端按 ⌥⌘P，再点 Fuwa 列表里的「独立参考窗」，就能单独移动日志画面。锁定后可直接点击下方的编辑器，在列表或菜单栏都能解锁。
- 只置顶一个窗口时，Fuwa 会收成小窗。置顶更多画面，列表会跟着长高，也可以自己调整大小。新版图标、使用指南、设置和浮窗控件支持七种语言。
- 在置顶列表按 ⌘O，输入应用名或窗口标题，用 ↑ ↓ 选择，回车置顶。按 ⌘R 刷新，Esc 取消。键盘选择会跳过已置顶的窗口。
- 按 ⇧⌘R 框选屏幕区域，用方向键微调。按 ⌘A 可选中指针所在的整块屏幕，回车确认。其他窗口如果盖住选区，也会出现在浮窗里。
- 从窗口选择器切换到框选时，选择器会自动收起。锁屏、睡眠或切换用户时，会取消排队中的捕捉请求。隐藏浮窗后，仍能在列表中看清暂停和锁定状态。
- Fuwa 在后台加载来源应用的图标。即使 macOS 的图标服务没有响应，你仍能选择窗口、管理置顶项。
- 需要 macOS 14 或更高版本。从 1.4.4 升级时，点「设置 → 检查更新」，也可以直接安装通用 DMG。沿用 1.4.4 的本地签名证书，未使用 Apple Developer ID 签名，未经过 Apple 公证。
- 开发期间在运行 macOS 27.0.1 的 Apple 芯片 Mac 上进行了自动化检查，并使用虚拟副屏实测了窗口和区域置顶。手动测试未覆盖 Intel Mac、实体副屏、首次授权弹窗以及真实锁屏或睡眠场景。从 1.4.4 在线升级需等更新源发布后才能验证。

## [1.5.0] - 2026-12-24

### English

- Unpublished release candidate (build 34). During Intel CI, a request to the macOS icon service blocked Fuwa’s main thread. Version 1.5.1 (build 35) supersedes this candidate.

### 中文

- 此候选版（构建号 34）未公开发布。Intel CI 测试发现，向 macOS 请求应用图标时，Fuwa 的主线程会被阻塞。此版本已由 1.5.1（构建号 35）取代。

## [1.4.4] - 2026-12-19

### English

- Region pins now share the eight-picture limit with window pins, including requests that are still being resolved, so Fuwa can no longer exceed its limit after pinning screen regions or briefly reject a valid pin.
- A paused Retina reference keeps its scale in points instead of jumping when the slider returns to 100%; new references at a screen corner try another diagonal instead of stacking exactly on an existing picture.
- A LaunchAgent without `RunAtLoad` now shows Launch at Login as off, matching what launchd will do.
- Crop and screen-region controls now have distinct labels in Simplified Chinese, Traditional Chinese, and Korean; leftover region-capture copy is localized (Return key, German informal wording, display titles).
- Launching Fuwa a second time brings the running copy forward; the privacy policy now documents region capture and the login LaunchAgent.
- VoiceOver reads the full menu-bar notice even when the visible title is shortened; pin and shortcut failures use the active language, and Cantonese (`yue`) falls back to Traditional Chinese.
- The release checksum verifier accepts filenames containing spaces.
- Requires macOS 14 or later; universal binary. Update from Settings or install the DMG. The package retains the project's stable local signature and is not Apple Developer ID signed or notarized. Automated tests, universal packaging, Sparkle framework-loading checks, and signature-pin verification were run on Apple Silicon; Intel hardware, native interactive acceptance, and a full updater installation were not revalidated.

### 中文

- 屏幕区域固定与窗口固定现在共用 8 个画面上限，进行中的请求也计入名额；修复固定多个区域后仍可继续固定窗口、或并发请求时误报上限的问题。
- 修复 Retina 参考画面暂停后缩放比例按像素计算、导致滑杆回到 100% 时画面跳变的问题；屏幕边缘的新参考窗在首个方向被边缘抵消时会尝试其他对角线，避免与原画面完全重叠。
- 缺少 `RunAtLoad` 的 LaunchAgent 现在会正确显示为未开启开机启动，与 launchd 的实际行为一致。
- 简体中文、繁体中文和韩文的“裁剪画面”与“固定屏幕区域”标签现已区分；补全区域固定相关文案的本地化（回车键、德语非正式用语、显示器标题）。
- 再次启动 Fuwa 会将正在运行的实例带到前台；隐私政策补充了区域固定与登录 LaunchAgent 的说明。
- 菜单栏提示标题被截断时 VoiceOver 仍会朗读完整内容；固定与快捷键失败提示会跟随当前语言；粤语（`yue`）系统语言会回退到繁体中文。
- 发布校验脚本现在支持文件名中包含空格的校验和文件。
- 需要 macOS 14 或更新版本；通用二进制。可在设置中更新或安装 DMG。安装包沿用项目稳定本地签名，未使用 Apple Developer ID 签名或 Apple 公证。已在 Apple Silicon 上完成自动化测试、通用包构建、Sparkle 框架加载检查与签名钉校验；Intel 实机、原生交互验收及完整更新安装流程未重新验证。

## [1.4.3] - 2026-12-07

### English

- Fixed Launch at Login failing on Macs where macOS reports `SMAppService.mainApp.status == .notFound` for the locally signed, unnotarized release build even when `Fuwa.app` is installed in `/Applications` or `~/Applications` (#35).
- `LaunchAtLoginController` now tries `SMAppService.mainApp` first, logs the real `SMAppService` status and `NSError` domain/code via `OSLog`, and falls back to a user LaunchAgent (`~/Library/LaunchAgents/app.yuxino.fuwa.plist`, passing `--launched-at-login` so Fuwa starts quietly without popping its main window) when Fuwa is installed in `/Applications` or `~/Applications`.
- Separated "move Fuwa to Applications" from system registration errors: when Launch at Login still cannot be updated for an installed copy, Fuwa reports the underlying error code in all seven languages and shows the **Open Login Items** button directly in Settings.
- Added unit tests covering `SMAppService` fallback, Applications path validation, LaunchAgent plist generation/cleanup, and localized error reporting.
- Requires macOS 14 or later; universal binary. Update from Settings or install the DMG. The package retains the project's stable local signature and is not Apple Developer ID signed or notarized. Automated tests, universal packaging, Sparkle framework-loading checks, and signature-pin verification were run on Apple Silicon; Intel hardware, an end-user login cycle on macOS 27.2.1, and a full updater installation were not revalidated.

### 中文

- 修复部分 Mac 上即使 `Fuwa.app` 已安装在 `/Applications` 或 `~/Applications`，仍因本地签名未公证导致 `SMAppService.mainApp.status == .notFound` 而无法开启“开机启动”的问题（#35）。
- `LaunchAtLoginController` 现在优先尝试 `SMAppService.mainApp`，通过 `OSLog` 记录真实的 `SMAppService` 状态与 `NSError` domain/code；当系统拒绝注册且 Fuwa 已安装在 `/Applications` 或 `~/Applications` 时，自动回退到用户级 LaunchAgent（`~/Library/LaunchAgents/app.yuxino.fuwa.plist`，附带 `--launched-at-login` 参数以静默启动、不主动弹出主窗口）。
- 区分“应用未放入应用程序目录”与“系统注册失败”：对已安装在应用程序目录中的副本，不再误报“请先移到应用程序文件夹”，而是在全部七种语言中展示真实错误码，并在设置页直接提供“打开登录项”按钮。
- 补充单元测试，覆盖 `SMAppService` 回退、`Applications` 目录判定、LaunchAgent plist 生成与清理以及多语言错误提示。
- 需要 macOS 14 或更新版本；通用二进制。可在设置中更新或安装 DMG。安装包沿用项目稳定本地签名，未使用 Apple Developer ID 签名或 Apple 公证。已在 Apple Silicon 上完成自动化测试、通用包构建、Sparkle 框架加载检查与签名钉校验；Intel 实机、macOS 27.2.1 完整重新登录自启周期及完整更新安装流程未全部重新验证。

## [1.4.2] - 2026-12-03

### English

- Aligned the macOS application icon canvas with the standard macOS HIG icon grid (`828 × 828` pure-white squircle centered inside `1024 × 1024`), matching the Dock and Finder size of sibling apps (`mimi`, `Kiri`) and system apps.
- Updated `AppIconVerification` to enforce the macOS outer margin alongside all ten standard and Retina ICNS representations.
- Refreshed the README application icon and seven-language demo previews to match the current Fuwa icon and website illustrations.
- Requires macOS 14 or later; universal binary. Update from Settings or install the DMG. The package retains the project's stable local signature and is not Apple Developer ID signed or notarized. Native launch, icon verification and packaging checks were run on Apple Silicon; Intel hardware and a full updater installation were not revalidated.

### 中文

- 将 macOS 应用图标对齐标准 macOS HIG 网格留白（`828 × 828` 纯白圆角底板居中于 `1024 × 1024`），在程序坞与访达中的视觉尺寸与 `mimi`、`Kiri` 及系统应用保持一致。
- 更新 `AppIconVerification` 图标校验逻辑，同步检查 macOS 外留白与全部 10 组标准及 Retina ICNS 表示。
- 同步更新仓库 README 图标与七种语言的交互演示预览图，与新版 Fuwa 图标及官网角色立绘保持一致。
- 需要 macOS 14 或更新版本；通用二进制。可在设置中更新或安装 DMG。安装包沿用项目稳定本地签名，未使用 Apple Developer ID 签名或 Apple 公证。已在 Apple Silicon 上完成图标校验、打包及本机验证；Intel 实机与完整更新安装流程未全部重新验证。

## [1.4.1] - 2026-12-02

### English

- Refined the macOS application icon within the `mimi / kiri / fuwa` circular badge family: sharper charcoal-ink linework, clearer contrast, an `F` star hairpin, a translucent floating window prop, and crisper `~ fuwa ~` lettering for better legibility in the Dock and Launchpad.
- Regenerated and verified all ten standard and Retina ICNS representations from the 1024 × 1024 true-alpha white squircle master.
- Requires macOS 14 or later; universal binary. Update from Settings or install the DMG. The package retains the project's stable local signature and is not Apple Developer ID signed or notarized. Native launch, icon verification and packaging checks were run on Apple Silicon; Intel hardware and a full updater installation were not revalidated.

### 中文

- 在 `mimi / kiri / fuwa` 同系列圆环角色徽章体系内精修 macOS 应用图标：提升炭黑线稿锐度与整体对比度，统一 `F` 星星发夹、半透明浮窗道具与更清晰的 `~ fuwa ~` 手写字样，在程序坞和启动台尺寸下更具辨识度。
- 基于 1024 × 1024 真透明白色圆角方形母版重新生成并校验全部 10 组标准与 Retina ICNS 表示。
- 需要 macOS 14 或更新版本；通用二进制。可在设置中更新或安装 DMG。安装包沿用项目稳定本地签名，未使用 Apple Developer ID 签名或 Apple 公证。已在 Apple Silicon 上完成图标校验、打包及本机验证；Intel 实机与完整更新安装流程未全部重新验证。

## [1.4.0] - 2026-12-02

### English

- Select Region (⇧⌘R, recordable in Settings): dim every display, drag a rectangle on any of them and pin it as a live reference. Release keeps the marquee, Return pins, Escape or a click without dragging cancels; a region whose display disappears marks its source unavailable.
- Region references open exactly over the selected rectangle and keep capturing it when dragged elsewhere; window references keep the automatic stagger.
- Hover toolbar on every reference: playback, frame rate (1/5/15/30/60), opacity (20–100%), corner radius (0–24 pt), Spaces scope, always-on-top, unpin and the full controls; it fades after the pointer leaves and hides while dragging or resizing.
- Per-reference always-on-top and corner radius, in the toolbar and in the controls panel.
- Redesigned mascot and app icon: bust-up silver-lavender bob with shaded depth, saturated periwinkle bow and a double-ring badge that stays legible at Dock size; true-alpha white squircle master with all ten standard/Retina ICNS representations.
- Reference pictures resize by dragging their lower-right corner (aspect kept) and by a new Scale slider (40–200%) in the controls panel; right-click size presets remain.
- Seven languages updated for every new string.
- Requires macOS 14 or later; universal binary. Update from Settings or install the DMG. The package retains the project's stable local signature and is not Apple Developer ID signed or notarized. Capture, region selection, hover toolbar and reference controls were exercised natively on Apple Silicon; Intel hardware, physical multi-display setups and a complete updater installation were not fully revalidated.

### 中文

- 选择区域（⇧⌘R，可在设置中录制）：所有显示器变暗，在任意屏幕拖出矩形并固定为实时参考窗。松开保留选框，回车固定，Esc 或不拖动的单击取消；区域所在显示器消失时标记来源不可用。
- 区域参考窗默认贴合所选矩形，拖走后仍截取原区域；窗口参考保留自动错开摆放。
- 每个参考窗的悬停工具栏：播放／暂停、帧率（1/5/15/30/60）、不透明度（20–100%）、圆角（0–24 pt）、空间范围、始终置顶、取消固定与完整控件；指针离开后淡出，拖动或调整大小时隐藏。
- 工具栏与控件面板同步的每参考窗始终置顶与圆角设置。
- 重新设计的吉祥物与应用图标：半身银紫短发、带阴影层次、饱和 periwinkle 蝴蝶结与双环徽章，Dock 尺寸下依然清晰；真透明白色圆角方形母版与全部 10 个标准/Retina ICNS 表示。
- 参考画面可拖动右下角手柄等比调整大小，控件面板新增缩放滑杆（40–200%）；右键尺寸预设保留。
- 全部新增文案覆盖七种语言。
- 需要 macOS 14 或更新版本；通用二进制。可在设置中更新或安装 DMG。安装包沿用项目稳定本地签名，未使用 Apple Developer ID 签名或 Apple 公证。已在 Apple Silicon 实机检查捕获、区域选择、悬停工具栏与参考窗控件；Intel 实机、实体多屏与完整更新安装流程未全部重新验证。

## [1.3.0] - 2026-10-20

### English

- A compact Getting Started guide explains permission, window selection and reference controls, and remains available in the sidebar.
- Window selection includes thumbnails; reference windows can be arranged in any corner of each display.
- Independent references can show an adjacent enlarged preview on hover and adjust opacity separately. Hovering makes a translucent reference clear again.
- Right-click a reference for small, medium and large sizes, or double-click to bring its source app forward.
- Optionally hold Control and Option to hide pictures temporarily; releasing either key restores their previous visibility.
- Requires macOS 14 or later. Update from Settings or install the DMG. The universal app retains its project signature and is not Apple Developer ID signed or notarized. Capture and reference controls were checked on Apple Silicon; Intel hardware, physical multi-display use, hover and held-key interactions, and a complete updater installation were not fully revalidated.

### 中文

- 简洁的使用指南说明授权、选窗和参考窗操作，可随时从侧栏重新打开。
- 选窗列表显示缩略图，参考窗可按各自屏幕整理到任意角落。
- 独立参考窗支持悬停时在旁边放大预览，并可单独调整不透明度；鼠标移入时恢复清晰。
- 右键可选择小、中、大尺寸；双击可将来源应用切到前台。
- 可在设置中启用按住 Control 和 Option 暂时隐藏画面，松开任一键后恢复原来的显示状态。
- 需要 macOS 14 或更新版本。可在设置中更新，或使用 DMG 安装。通用包沿用项目签名，未使用 Apple Developer ID 签名或 Apple 公证。已在 Apple Silicon 上检查捕获及参考窗操作；Intel 实机、实体多屏、悬停与按住快捷键的交互，以及完整更新安装流程未全部重新验证。

## [1.2.2] - 2026-10-15

### English

- Record shortcuts such as Command-Q without triggering Fuwa's menu commands while recording.
- Clearing pinned windows no longer reports normal cancellation as an error or replaces a newer error message.
- Pause Picture in the menu waits until a newly selected capture area is ready, matching the window controls.
- Update checks explain when a newer release is incompatible with your Mac instead of saying Fuwa is up to date.
- Requires macOS 14 or later. Update in Settings, or quit Fuwa and replace it using the DMG. The universal app retains its existing project signature; it is not Apple Developer ID signed or notarized. macOS may require approval in Privacy & Security on first launch. Intel hardware and a complete updater installation were not rechecked.

### 中文

- 录制 Command-Q 等快捷键时，不再意外触发 Fuwa 的菜单命令。
- 清空固定窗口时，正常取消不再被误报为错误，也不会覆盖较新的错误提示。
- 菜单中的“暂停画面”会等待新选择的捕获区域准备好，与窗口内按钮保持一致。
- 新版与当前 Mac 不兼容时，更新检查会说明原因，不再误报“已是最新版本”。
- 需要 macOS 14 或更新版本。可在设置中更新，或退出 Fuwa 后使用 DMG 替换旧版。通用包沿用现有项目签名，未使用 Apple Developer ID 签名或 Apple 公证；首次打开时，macOS 可能要求在“隐私与安全性”中批准。本次未重新验证 Intel 实机及完整更新安装流程。

## [1.2.1] - 2026-10-11

### English

- Move the pointer over a floating picture and press the pin shortcut to remove it, including after switching to another app.
- Hover over the gray help icons to see explanations. The icons stay gray, and the wording is easier to understand.
- Download the DMG, open it, and drag Fuwa into Applications. In-app updates use the same signed DMG.
- Requires macOS 14 or later and supports Apple Silicon and Intel. Update from Settings, or quit Fuwa before replacing it in Applications.
- The app uses the existing project signature and is not Apple Developer ID signed or notarized. macOS may ask you to approve its first launch in Privacy & Security. Intel hardware was not rechecked for this release.

### 中文

- 鼠标放在浮窗上，按固定快捷键就能取消它的置顶；切换到别的 App 后再回来也能正常使用。
- 把鼠标放在灰色帮助图标上就能看到说明，图标不会变蓝，说明也更容易看懂。
- 下载 DMG，打开后把 Fuwa 拖进 Applications 就能安装。应用内更新也使用同一个签名 DMG。
- 需要 macOS 14 或更新版本，支持 Apple Silicon 和 Intel。可在设置中更新，也可先退出 Fuwa，再替换“应用程序”里的旧版。
- 应用沿用现有项目签名，未使用 Apple Developer ID 签名或 Apple 公证。首次打开时，macOS 可能要求在“隐私与安全性”中批准。本次未重新验证 Intel 实机。

## [1.2.0] - 2026-10-10

### English

- Move and resize an independent reference window, or select just the part of a picture you need.
- Temporarily hide and restore all pinned pictures with a separate, customizable shortcut. Playback choices and settings are preserved.
- Show references across all Spaces, in the current Space, or only while a selected app is active. Remember frame rates by source app and save resources when the picture is still.
- Group Settings more clearly and make window options and help popovers narrower. The optional “Picture unchanged” setting now explains what appears and where.
- Requires macOS 14 or later. Update through Settings, or quit Fuwa and replace the app in Applications. The Apple Silicon/Intel universal package retains the existing local signature and signed updater; it is not Apple Developer ID signed or notarized.
- Automated checks and generated-window capture checks passed on Apple Silicon. Intel hardware, physical external displays and a complete updater installation were not revalidated.

### 中文

- 使用可独立移动、调整大小的参考窗，或框选只需要查看的局部画面。
- 使用独立、可自定义的快捷键暂时隐藏和恢复全部置顶画面，保留播放选择与设置。
- 选择在所有空间、当前空间，或仅在指定应用处于前台时显示参考画面。按来源应用记住帧率，画面静止时自动节省资源。
- 重新整理设置分组，收窄窗口选项和帮助弹窗。可选的“画面未变化”提示说明了显示内容及位置。
- 需要 macOS 14 或更新版本。可在设置中更新，或退出 Fuwa 后替换“应用程序”中的应用。Apple Silicon/Intel 通用包沿用现有本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。
- 自动检查和测试窗口捕获检查已在 Apple Silicon 上通过；本次未重新验收 Intel 实机、实体外接屏及完整更新安装流程。

## [1.1.1] - 2026-10-10

### English

- Replace the menu-bar panel with a native menu. Pin a window, pause or resume its picture, and unpin directly from the menu; Settings and window selection open in the main window.
- New pinned windows keep their original resolution. Use the gear beside a window to lower its picture quality independently and save memory.
- Fix Keep in Dock so it controls only the Dock icon, without hiding the open Fuwa window. The choice survives restarting and reopening.
- Rename Freeze to Pause Picture, simplify window controls, and move extra explanations into help tooltips. Remove Go to Original Window and its Accessibility permission requirement.
- Add Traditional Chinese, Japanese, Korean, French and German alongside English and Simplified Chinese, with a consistent language dropdown.
- Requires macOS 14 or later. Use Check for Updates, or quit Fuwa and replace the app in Applications. The Apple Silicon/Intel universal package keeps the existing local signature and signed updater; it is not Apple Developer ID signed or notarized.
- Automated checks passed. The redesigned menu's interactive behavior, Intel hardware and a complete updater installation were not revalidated for this release.

### 中文

- 菜单栏改用系统原生菜单，可直接固定窗口、暂停或继续画面、取消固定；设置和窗口选择在主窗口中打开。
- 新固定的窗口默认保留原始分辨率。点击窗口旁的齿轮，可单独调低这个窗口的清晰度，节省内存。
- 修复“保留 Dock 图标”开关：只控制 Dock 图标，不会隐藏已打开的 Fuwa 窗口；重启和重新打开后仍保留选择。
- 将“冻结”改为“暂停画面”，精简窗口控件，额外说明放到帮助图标的提示中。移除“回到原窗口”，不再需要辅助功能权限。
- 在简体中文和英语之外，新增繁体中文、日语、韩语、法语和德语，并统一语言下拉框样式。
- 需要 macOS 14 或更新版本。可使用“检查更新”，或退出 Fuwa 后替换“应用程序”中的应用。Apple Silicon/Intel 通用包沿用现有本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。
- 自动检查已通过。本次未重新验收新版菜单的实际交互、Intel 实机及完整更新安装流程。

## [1.1.0] - 2026-10-03

### English

- Add a persistent Keep in Dock preference in Settings. When turned off, the Dock icon appears only while Fuwa's main window is open; Fuwa remains available in the menu bar. Existing installations keep the Dock icon by default.
- Refine the management window and Settings layout, and make the menu-bar panel smaller with tighter spacing. Fit pinned rows to the available space and keep larger lists scrollable.
- Rename Clear All to Unpin All and Reveal Source to Go to Original Window. Hide the original-window action when its source has closed, and simplify the panel's explanatory text.
- Requires macOS 14 or later. Use Check for Updates, or quit Fuwa and replace the app in Applications. The universal Apple Silicon/Intel package retains the existing local signature and signed updater; it is not Apple Developer ID signed or notarized. macOS may require approval in Privacy & Security on first installation; do not disable Gatekeeper.
- Strict builds, logic and native regression tests, English/Chinese offscreen component layouts, and package signing/framework-loading checks passed on Apple Silicon. Offscreen rendering does not prove interactive capture or permission behavior. Intel hardware, fresh permission prompts, live capture, and the complete updater installation were not revalidated for this release.

### 中文

- 在设置中新增可保存的“保留 Dock 图标”选项。关闭后，仅在 Fuwa 主窗口打开时显示 Dock 图标，仍可从菜单栏打开 Fuwa。已有安装默认保留 Dock 图标。
- 调整管理窗口和设置页布局，缩小菜单栏面板并收紧间距。固定窗口行随可用空间调整，较长列表保持可滚动。
- 将“全部清除”改为“全部取消固定”，“显示源窗口”改为“回到原窗口”。源窗口关闭后隐藏对应操作，并精简面板说明文字。
- 需要 macOS 14 或更新版本。可使用“检查更新”，或退出 Fuwa 后替换“应用程序”中的应用。Apple Silicon/Intel Universal 包沿用现有本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。首次安装可能需要在“隐私与安全性”中批准；不要关闭 Gatekeeper。
- 已在 Apple Silicon 上通过严格构建、逻辑及原生回归测试、中英文组件离屏布局检查，以及安装包签名和框架加载检查。离屏渲染不代表采集交互或权限行为验收通过。本次未重新验证 Intel 实机、首次权限弹窗、实时采集和完整更新安装流程。

## [1.0.1] - 2026-09-23

### English

- Choose Follow System, 简体中文, or English in Settings → General → Language. The interface and menus update immediately, and Fuwa remembers your choice after restarting.
- Requires macOS 14 or later. Use Check for Updates, or quit Fuwa and replace the app in Applications. The universal Apple Silicon/Intel package retains the existing local signature and signed updater; it is not Apple Developer ID signed or notarized. Language persistence and menu regression tests passed, and Chinese/English settings layouts were rendered and checked. Intel hardware and the complete updater installation were not revalidated.

### 中文

- 在“设置 → 通用 → 语言”中选择跟随系统、简体中文或 English。界面和菜单立即更新，重启后保留选择。
- 需要 macOS 14 或更新版本。可使用“检查更新”，或退出 Fuwa 后替换“应用程序”中的应用。Apple Silicon/Intel Universal 包沿用现有本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。语言保存和菜单回归测试通过，中英文设置页已渲染检查；未重新验证 Intel 实机和完整更新安装流程。


## [1.0.0] - 2026-09-23

### English

- Fuwa 1.0 keeps a live view of a Mac window above your other apps, so a reference image, document, or tutorial stays in sight while you work. Freeze a frame when you want to keep it still, or use Reveal Source to interact with the original window.
- Includes the recent mixed-scale display capture fixes, recovery of off-screen frozen views after display removal, and controls that stay hidden until requested. This release promotes the current feature set to 1.0; it does not introduce a new capture engine.
- Requires macOS 14 or later. Quit Fuwa, replace the app in Applications, and reopen it, or use Check for Updates. The universal Apple Silicon/Intel package retains the existing local signature and signed updater; it is not Apple Developer ID signed or notarized. Automated regression checks passed. Earlier native virtual-display checks cover the recent capture fixes; physical external-display hardware, Intel hardware, and a complete updater installation were not revalidated for this release.

### 中文

- Fuwa 1.0 将 Mac 窗口的实时画面置顶，让参考图片、文档或教程在工作时一直可见。需要保留某一帧时可以冻结画面，需要操作原窗口时选择“显示源窗口”。
- 包含近期的跨缩放屏幕采集修复、移除副屏后的冻结画面归位，以及默认隐藏、按需打开的控制条。这一版将当前功能正式定为 1.0，没有更换采集实现。
- 需要 macOS 14 或更新版本。可退出 Fuwa，替换“应用程序”中的应用后重新打开，也可使用“检查更新”。Apple Silicon/Intel Universal 包沿用现有本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。自动回归检查通过；此前的原生虚拟屏测试覆盖了近期采集修复，本次未重新验证实体外接屏硬件、Intel 实机和完整更新安装流程。

## [0.1.18] - 2026-09-23

### English

- Keep floating controls hidden when pinning, freezing, or resuming a window. Open them explicitly from Fuwa's window list or menu when needed; pressing Escape or moving focus elsewhere dismisses them without unpinning the window.
- Requires macOS 14 or later. Quit and reopen Fuwa after updating. The universal package retains the existing local signature and signed updater; it is not Apple Developer ID signed or notarized. Native regression and logic tests passed. Intel hardware and a complete updater installation were not revalidated.

### 中文

- 固定、冻结或恢复窗口时不再自动显示浮动控制条。需要时可从 Fuwa 的窗口列表或菜单主动打开；按 Escape 或将焦点移到其他窗口即可收起，不会取消置顶。
- 需要 macOS 14 或更新版本。更新后退出并重新打开 Fuwa。Universal 包沿用现有本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。原生回归和逻辑测试通过；未重新验证 Intel 实机和完整更新安装流程。

## [0.1.17] - 2026-09-23

### English

- Fix pinned window images shrinking into a corner or retaining the wrong resolution after moving between Retina and standard-resolution displays. Capture now follows the scale reported by each incoming frame and keeps the image fitted while the capture size changes.
- Verified both directions between a built-in 2× Retina display and a 1× virtual display using the real capture pipeline: changing counter pixels, full image coverage, unchanged frozen pixels, and live frames after resume and virtual-display removal. Automated regression and logic tests passed. This does not validate physical external-display hardware, every layout, Intel hardware, or a full updater installation.
- Requires macOS 14 or later. Quit and reopen Fuwa after updating. The universal package uses the existing local signature and signed updater; it is not Apple Developer ID signed or notarized.

### 中文

- 修复窗口在 Retina 屏和普通分辨率屏幕之间移动后，置顶画面缩到角落或沿用错误分辨率的问题。现在根据每个采集帧报告的缩放比例调整尺寸，并在尺寸切换期间保持画面铺满。
- 已用真实采集流程验证内置 2× Retina 屏与 1× 虚拟屏之间的双向移动：计数画面持续更新、画面完整、冻结像素保持不变，恢复及移除虚拟屏后仍能收到实时画面。自动回归和逻辑测试通过。未验证实体外接屏硬件、所有排列方式、Intel 实机或完整更新安装流程。
- 需要 macOS 14 或更新版本。更新后退出并重新打开 Fuwa。Universal 包沿用现有本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。

## [0.1.16] - 2026-09-23

### English

- Handle display-layout changes even while every pin is frozen. Bring a fully off-screen frozen view onto the nearest remaining display, preserving its aspect ratio and leaving visible or partially visible views in place.
- Reposition floating controls when screen usable bounds change even if the source window has not moved. Recover frozen-view placement when opening its controls from the menu bar.
- Requires macOS 14 or later. The universal package retains the existing local signature and signed updater, without Apple Developer ID signing or notarization. Logic tests and 13 native regression tests passed, including simulated left/right/above/below display removal and oversized frozen views. Only one built-in Retina display was connected; physical multi-monitor movement, mixed-DPI capture, hot-plugging, Intel hardware, and a complete updater installation were not revalidated.

### 中文

- 即使所有固定窗口都已冻结，也会处理屏幕布局变化。将完全移出屏幕的冻结画面按比例放回最近的剩余屏幕；仍可见或部分可见的窗口保持原位。
- 屏幕可用区域变化时，即使源窗口没有移动，也重新定位浮动控制条。从菜单栏打开控制条时，同样检查冻结画面是否需要恢复到屏幕内。
- 需要 macOS 14 或更新版本。Universal 包沿用现有本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。逻辑测试和 13 项原生回归测试通过，包括模拟左、右、上、下副屏断开及超大冻结画面的恢复。当前仅连接内置 Retina 屏；未重新实测实体多屏移动、混合缩放采集、热插拔、Intel 实机和完整更新安装流程。

## [0.1.15] - 2026-09-23

### English

- Remove the startup override of the application icon so macOS renders the Dock icon from the app bundle normally. The existing portrait, white background, icon files, and in-app layout are unchanged.
- Requires macOS 14 or later. Quit and reopen Fuwa after updating. The universal Apple Silicon/Intel package retains the existing local signature and signed updater; it is not Apple Developer ID signed or notarized. Strict universal builds, logic tests, and 11 native regression tests passed; installation, launch, and before/after Dock screenshots were checked on Apple Silicon. Intel hardware and a full updater-install cycle were not revalidated.

### 中文

- 移除启动时强制替换应用图标的代码，让 macOS 按应用包的默认方式显示 Dock 图标。保留原头像、白色底板、图标文件及应用内布局。
- 需要 macOS 14 或更新版本。更新后退出并重新打开 Fuwa。Apple Silicon/Intel Universal 包沿用现有本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。已通过严格 Universal 构建、逻辑测试及 11 项原生回归测试，并在 Apple Silicon 上检查安装、启动和修复前后的 Dock 截图；未重新验证 Intel 实机和完整更新安装流程。

## [0.1.14] - 2026-09-22

### English

- Explain window pinning directly in the main window and empty state, with reference images, documents, and tutorials as examples. Clarify that the pinned view updates live and that Reveal Source opens the original window for interaction.
- Keep the existing application logo, white interface, keyboard shortcuts, and pinning behavior.
- Requires macOS 14 or later. Update in the app or quit Fuwa and replace it in Applications. The universal Apple Silicon/Intel package uses the existing local signing identity and signed updater; it is not Apple Developer ID signed or notarized. Strict universal compilation, logic tests, 11 native regression tests, icon validation, code-signature verification, and the bundled-framework loading check passed on Apple Silicon. Interactive use, Intel hardware, and a full update-install cycle were not revalidated for this copy-only change.

### 中文

- 在主窗口和空状态中直接说明窗口置顶的用途，以参考图片、文档和教程为例。说明置顶画面会实时更新，需要点击或编辑内容时使用“显示源窗口”。
- 保留现有应用 Logo、白色界面、快捷键和窗口固定行为。
- 需要 macOS 14 或更新版本。可在应用内更新，或退出 Fuwa 后替换“应用程序”中的旧版。Apple Silicon/Intel Universal 包沿用现有本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。已在 Apple Silicon 上通过严格 Universal 编译、逻辑测试、11 项原生回归测试、图标校验、代码签名验证及内置框架加载检查。本次仅调整文案，未重新验收交互操作、Intel 实机和完整更新安装流程。

## [0.1.13] - 2026-09-22

### English

- Load the bundled app icon directly so in-app branding follows the installed version. The existing application logo and its white space are preserved.
- Unify settings typography, improve explanatory text contrast and wrapping, and group permissions with their status. Replace the repeated Settings section with General, show Change beside the shortcut, and align English/Chinese guidance with the available actions.
- Complete feedback for borderless actions and icon buttons with consistent hover, pressed, disabled, and keyboard-focus states. Enlarge compact targets, retain native menu behavior, and use AppKit hand cursors for link-style actions without intercepting clicks. Add Command-O for the window picker and Command-comma for settings.

- Requires macOS 14 or later. Update in the app, or quit Fuwa and replace it in Applications. The universal Apple Silicon/Intel package retains the stable local signature and signed updater; it is not Apple Developer ID signed or notarized. Logic and native presentation tests, icon checks, and installed Apple Silicon launch/settings checks passed. Intel hardware and the complete update-install cycle were not revalidated.

### 中文

- 应用内直接加载随包图标，确保窗口中的品牌图标与当前安装版本一致；保留现有应用 Logo 和留白。
- 统一设置页文字层级，改善说明文字的对比度和换行，将权限名称与状态放在一起。重复的“设置”分组改为“通用”，快捷键旁明确显示“更改”，并使中英文说明与实际可用操作一致。
- 为文字操作和图标按钮补齐一致的悬停、按下、禁用及键盘焦点反馈，扩大紧凑控件的点击区域，保留原生菜单交互；链接类操作使用 AppKit 手形光标且不拦截点击。新增 Command-O 打开窗口选择器、Command-逗号打开设置。

- 需要 macOS 14 或更新版本。可在应用内更新，或退出 Fuwa 后替换“应用程序”中的旧版。Apple Silicon/Intel Universal 包沿用稳定本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。已通过逻辑测试、原生界面测试、图标校验及 Apple Silicon 安装后的启动与设置检查；未重新验证 Intel 实机和完整更新安装流程。

## [0.1.12] - 2026-09-21

### English

- Give management, settings, the menu-bar panel, window picker, and floating controls a consistent white appearance, including in macOS Dark Mode. Use a pale sidebar, quieter section dividers, a compact shortcut label, and a prominent neutral window-picker action while preserving interaction feedback.
- Refine the existing character icon with a smaller portrait and more white space, retaining the rounded-square silhouette and transparent corners.
- Requires macOS 14 or later. Existing users can update in the app or quit Fuwa and replace it in Applications. The universal Apple Silicon/Intel package retains the stable local signature and signed updater; it is not Apple Developer ID signed or notarized. Builds, logic tests, icon validation, and native appearance checks passed on Apple Silicon. Intel hardware, fresh permission prompts, and the complete update-install cycle were not revalidated.

### 中文

- 将管理窗口、设置、菜单栏面板、窗口选择器与悬浮控制条统一为白色外观，在 macOS 深色模式下也保持白底。使用浅色侧栏、轻量分隔线、紧凑快捷键标签和更醒目的中性主按钮，并保留交互状态反馈。
- 调整现有人物图标的头像占比，增加白色留白，保留圆角方形轮廓和透明外角。
- 需要 macOS 14 或更新版本。现有用户可在应用内更新，或退出 Fuwa 后替换“应用程序”中的旧版。Apple Silicon/Intel Universal 包沿用稳定本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。已在 Apple Silicon 上通过构建、逻辑测试、图标校验和原生外观检查；未重新验证 Intel 实机、首次权限弹窗与完整更新安装过程。

## [0.1.11] - 2026-09-19

### English

- Add distinct hover and pressed feedback to management actions, window-picker rows, and clickable pin titles. The sidebar now marks the selected page with a persistent indicator and outline. Disabled controls do not react to hover; hover transitions respect Reduce Motion.
- Includes the management-window stacking fix from 0.1.10. Requires macOS 14 or later; the universal package uses Fuwa's stable local signature and signed updater, without Apple Developer ID signing or notarization. Intel hardware and the complete update-install cycle were not revalidated.

### 中文

- 为管理按钮、窗口选择列表和可点击的固定窗口标题补上明确的悬停与按下反馈；侧栏用常驻标记和轮廓区分当前页面。禁用控件不响应悬停，悬停过渡遵循“减少动态效果”设置。
- 包含 0.1.10 的管理窗口层级修复。需要 macOS 14 或更新版本；Universal 包沿用稳定本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。未重新验证 Intel 实机和完整更新安装过程。

## [0.1.10] - 2026-09-19

### English

- Keep the active management window above pinned mirrors and their controls so pins remain manageable. Restore its normal window level when switching to another app.

- Requires macOS 14 or later. The universal archive retains Fuwa's stable local signature and signed updater; it is not Apple Developer ID signed or notarized. Native window-order regression checks passed on Apple Silicon; Intel hardware and a full update-install cycle were not revalidated.

### 中文

- 管理窗口激活时显示在固定镜像及控制条上方，避免管理操作被遮挡；切换到其他应用后恢复普通窗口层级。
- 需要 macOS 14 或更新版本。Universal 安装包沿用稳定本地签名和签名更新源，未使用 Apple Developer ID 签名或 Apple 公证。Apple Silicon 原生窗口层级回归检查已通过；未重新验证 Intel 实机和完整更新安装过程。

## [0.1.9] - 2026-09-19

### English

#### Improved

- Redesigned the native management window with a dedicated sidebar, useful empty state, and a searchable window picker. Choosing a window preserves its exact identity; already-pinned windows cannot be accidentally toggled off from a stale picker row.
- Added labeled floating controls for Freeze, Resume, Reveal Source, and Unpin, with keyboard focus and clear live/frozen/source-closed states. Mirror pixels remain click-through, and removing a pin leaves its source window open.
- Added a native right-click menu and pin count to the menu bar, including per-window actions, settings, and direct quit. Busy and unavailable actions are disabled.
- Kept floating controls inside display bounds and selected the display using overlap and nearest-screen fallback, including negative screen coordinates. The management window opens on normal launch, while login-item launch stays quiet.

#### Installation and verification

- Requires macOS 14 or later. `Fuwa-0.1.9.zip` contains a universal Apple Silicon/Intel application. Existing users can use the signed in-app updater; manual downloads should replace Fuwa in Applications after quitting it.
- Uses Fuwa's maintained local signing identity. This package is not Apple Developer ID signed or notarized; macOS may require approval through Privacy & Security on first installation. Do not disable Gatekeeper.
- Strict builds, automated logic/state tests, English/Chinese offscreen native layouts, and signing/framework-loading checks passed. Native Apple Silicon checks covered window selection, live pinning, freeze/resume, source reveal, and exit with a pin. Actual secondary-display/Space behavior, Intel hardware, and a complete update-install cycle were not revalidated for this release. Cross-display geometry was tested with simulated arrangements; this is not physical multi-display acceptance.

### 中文

#### 改进

- 重做原生管理窗口，加入独立侧栏、空状态说明和可搜索的窗口选择器。选择窗口时保留其精确身份，过期列表中的已固定窗口不会被误取消固定。
- 新增带文字的浮窗控制：冻结、恢复实时、显示源窗口和取消固定，支持键盘聚焦，并清楚区分实时、已冻结和源窗口已关闭。镜像画面保持鼠标穿透，取消固定不会关闭源窗口。
- 菜单栏新增原生右键菜单和固定数量，可直接操作各窗口、打开设置和退出；忙碌或不可用的操作会禁用。
- 浮窗控制保持在显示器可见范围内，按窗口交叠面积和最近显示器选择位置，支持负坐标屏幕。正常启动显示管理窗口，登录项启动保持安静。

#### 安装与验证

- 需要 macOS 14 或更新版本。`Fuwa-0.1.9.zip` 包含支持 Apple Silicon 与 Intel 的 Universal 应用。现有用户可使用签名的应用内更新；手动下载时请先退出 Fuwa，再替换“应用程序”中的 Fuwa。
- 沿用 Fuwa 的稳定本地签名身份，未使用 Apple Developer ID 签名，也未经 Apple 公证；首次安装可能需要在“隐私与安全性”中手动批准。不要关闭 Gatekeeper。
- 严格构建、自动化逻辑与状态测试、中英文原生界面离屏渲染、签名及框架加载检查已通过。Apple Silicon 原生验收覆盖选窗、实时固定、冻结与恢复、显示源窗口和带固定窗口退出。本版本尚未重新验收真实副屏/桌面空间行为、Intel 实机和完整更新安装过程；跨屏几何使用模拟布局测试，不代表物理多屏验收通过。

## [0.1.8] - 2026-09-18

### English

#### Added

- Fuwa now keeps an icon in the Dock. Clicking the Dock icon, or reopening Fuwa from Finder or Launchpad, shows the same Pins and Settings content in a regular window that can be closed or minimized without quitting the app. The menu bar popover is unchanged, and both entry points share one state.

#### Fixed

- Filled the app icon's rounded-square background with the portrait's original white so Launchpad and the Dock no longer show a gray plate around the circular Fuwa portrait. The mascot, `F` clip, star accessory, and transparent corners are unchanged.

### 中文

#### 新增

- Fuwa 现在常驻 Dock。点击 Dock 图标，或从访达、启动台重新打开 Fuwa，会在常规窗口中显示与菜单栏相同的 Pins 与设置内容；关闭或最小化该窗口不会退出 App。菜单栏 popover 保持不变，两个入口共用同一份状态。

#### 修复

- 为应用图标补上与头像原白底一致的圆角方形底色，启动台和 Dock 不再在圆形头像周围露出灰色底板。角色、`F` 发夹、星形配饰和透明圆角保持不变。

## [0.1.7] - 2026-09-07

### English

#### Fixed

- Fixed a launch-time Sparkle loading failure in packages signed with the maintained local certificate. Local signatures without an Apple Team ID now receive the host-only library-validation exception; other Hardened Runtime protections and signed-update verification remain enabled.
- Prevented an older cancelled pin request from clearing a newer request for the same window, and stopped counting starting sessions twice against the eight-window limit.
- Preserved the previous frozen frame when Resume loses its stream or source before the first new frame. Closed sources remain non-resumable.

#### Changed

- Reduced repeated application-metadata lookups when checking one source window.
- Removed compile-time Sparkle declarations from the distributed app and increased ZIP compression while retaining updater helpers and runtime resources. Added an actual framework-loading check to packaging.
- Fuwa is now maintained for macOS only. Removed the native Windows implementation, installers, CI jobs, and Windows release requirements; historical Windows packages remain available in their existing Releases but are no longer maintained.
- Release promotion now accepts the reviewed universal macOS archive and checksum, then produces its signed Sparkle feed and single-platform `latest.json`. The macOS app, signing identity, update public key, and feed URL are unchanged.

### 中文

#### 修复

- 修复使用稳定本地证书签名的包在启动时无法加载 Sparkle。没有 Apple Team ID 的本地签名仅为宿主启用 library-validation 例外，其他 hardened runtime 保护与更新签名验证仍启用。
- 防止已取消的旧固定请求清除同窗口的新请求，启动中的会话不再被重复计入八窗口限制。
- 恢复过程中若流或源在新首帧前消失，保留之前冻结的画面；已经关闭的源仍不可恢复。

#### 调整

- 检查单个源窗口时减少重复应用元数据查询。
- 分发应用移除 Sparkle 编译期声明并加强 ZIP 压缩，保留更新助手和运行时资源；打包新增实际框架加载检查。
- 此后只维护 macOS，移除 Windows 原生实现、安装器、CI 和发布要求。旧 Windows 包保留在原 Release 中，不再维护。
- 发布流程接收经过审核的 macOS Universal 包及校验文件，生成签名 Sparkle feed 和单平台 `latest.json`；应用、签名身份、更新公钥和 feed 地址不变。

## [0.1.6] - 2026-09-02

### Fixed

- Kept signed `latest.json` and every platform appcast strictly machine-readable by resolving annotated tags to their commit before producing the single-line RFC 2822 publication date.
- Made release verification reject multiline or timezone-free publication dates and require Sparkle's complete signed-feed comment on every production appcast.

## [0.1.5] - 2026-09-02

### Added

- Added a user-initiated, signed in-app updater: Sparkle 2.9.6 with Fuwa-owned progress and restart controls on macOS, and WinSparkle 0.9.4 native update UI on Windows x64 and ARM64.
- Added Ed25519-signed platform feeds, detached signatures, and a machine-readable `latest.json` whose package URLs, sizes, SHA-256 hashes, architectures, versions, and signatures are generated from the exact release assets.
- Added fail-closed updater state, metadata, malformed-feed, signature, cancellation, unknown-length, retry, and duplicate-action checks in local tests and the protected release workflow.

### Changed

- The Settings update action now checks inside Fuwa; GitHub Releases is shown only as a recovery path after an update failure.
- Release promotion now signs the exact reviewed packages with a GitHub Actions secret, verifies both valid and altered payloads, and publishes only after the signed nineteen-file asset set is stable.

## [0.1.4] - 2026-09-02

### Changed

- Reduced the universal macOS archive and installed app footprint with size-optimized Swift release builds and lossless ICNS recompression, while preserving every standard and Retina icon representation.

## [0.1.3] - 2026-09-01

### Fixed

- Kept the Windows About dialog aligned with the canonical release version instead of displaying a stale hard-coded value.
- Extended Windows native acceptance to verify that the per-user desktop shortcut is installed and removed cleanly.
- Made release checksum verification compatible with the default macOS Bash while preserving strict LF and Windows CRLF parsing.

### Changed

- Removed redundant Windows mirror lifecycle state and its duplicate tests; the session now derives activity directly from its owned Win32 window and DWM thumbnail resources.

## [0.1.2] - 2026-09-01

### Added

- Added a native Windows 11 control-window and system-tray app that mirrors one selected ordinary top-level window through the public DWM thumbnail API, with `Ctrl+Alt+P`, composite source-identity revalidation, click-through topmost presentation, source reveal, and lock/suspend cleanup.
- Added strict native x64 and ARM64 Windows builds, deterministic core tests, per-user Inno Setup installers, SHA-256 files, and static artifact/import verification in CI without publishing a Release.
- Added a desktop shortcut to the per-user Windows installer alongside its Start-menu entry and uninstaller.

### Changed

- Defined Finder Quick Look as macOS-only. Windows Explorer and preview applications are supported only when they expose an ordinary eligible top-level window.
- Documented Windows topmost, secure-desktop, virtual-desktop, protected-content, minimized-window, signing, permission, and privacy boundaries separately from macOS behavior.

## [0.1.1] - 2026-08-28

### Added

- Added a Settings shortcut for opening the latest Fuwa release in the default browser.

### Fixed

- Removed the app icon's extra outer matte and included every standard and Retina ICNS size.
- Request Screen Recording only once instead of invoking the macOS permission request again after every denied pin attempt.
- Retry the original pin once when that first Screen Recording request is granted, instead of reporting a false denial.
- Require one stable signing identity and verify the full designated requirement before replacing the canonical local installation, preventing rebuilt apps from repeatedly losing Screen Recording and Accessibility grants.
- Preserve transient Finder Quick Look targets before the menu-bar popover takes focus, including system-hosted previews whose ScreenCaptureKit owner PID differs from WindowServer metadata.
- Keep overlays available across Stage Manager app sets, confirm source-app activation before raising it, and restore explicitly minimized source windows.
- Stop captures that never produce a complete first frame while preserving an existing frozen frame after a failed Resume.

### Changed

- Source builds now fail closed when no stable signing identity exists; runnable ad-hoc bundles are not produced.
- Live capture surfaces are capped at four megapixels per pin, and universal packaging now validates both requested architectures.
- Replaced the neutral prototype icon with an original Fuwa mascot that belongs to the same visual family as Kiri and mimi, and aligned both README headers with that product system.
- Added a reproducible icon pipeline and CI freshness check so the committed `.icns` cannot drift from the transparent PNG master.
- Collapsed the empty Pins area into a compact popover while keeping the full management list for active pins.

## [0.1.0] - 2026-08-26

### Added

- Native macOS 14+ menu bar app for pinning the intended window of the foreground app as a floating ScreenCaptureKit mirror while ignoring known cross-app and system overlays.
- Precise targeting for ordinary app windows and transient Finder Quick Look windows.
- Editable `⌥⌘P` default global shortcut.
- Multiple independent pins with live, manual freeze, resume, and unpin controls.
- Last-frame preservation when a source window closes after a complete frame arrives.
- Optional `Interact` and `Reveal Source` actions that activate and raise the real source through Accessibility without injecting input.
- Local-first privacy handling with no network access or telemetry and immediate pixel cleanup on lock, sleep, user switch, and quit.
- App-wide cleanup when Screen Recording access is detected as revoked, including already frozen pins.
- Explicit rejection of SecurityAgent and local-authentication surfaces without falling through to content behind them.
- Dependency-free Swift logic test executable and strict macOS CI.

[Unreleased]: https://github.com/yuxino/fuwa/compare/v1.6.0...HEAD
[1.6.0]: https://github.com/yuxino/fuwa/compare/v1.5.3...v1.6.0
[1.5.3]: https://github.com/yuxino/fuwa/compare/v1.5.2...v1.5.3
[1.5.2]: https://github.com/yuxino/fuwa/compare/v1.5.1...v1.5.2
[0.1.8]: https://github.com/yuxino/fuwa/compare/v0.1.7...v0.1.8
[0.1.7]: https://github.com/yuxino/fuwa/compare/v0.1.6...v0.1.7
[0.1.6]: https://github.com/yuxino/fuwa/compare/v0.1.5...v0.1.6
[0.1.5]: https://github.com/yuxino/fuwa/compare/v0.1.4...v0.1.5
[0.1.4]: https://github.com/yuxino/fuwa/compare/v0.1.3...v0.1.4
[0.1.3]: https://github.com/yuxino/fuwa/compare/v0.1.2...v0.1.3
[0.1.2]: https://github.com/yuxino/fuwa/compare/v0.1.1...v0.1.2
[0.1.1]: https://github.com/yuxino/fuwa/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/yuxino/fuwa/releases/tag/v0.1.0
