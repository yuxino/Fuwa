# Fuwa Privacy Policy

Last updated: December 8, 2026

Fuwa is a local-first macOS utility with no analytics, advertising, telemetry, or user account system. It makes network requests only after you explicitly choose `Check for Updates`: Fuwa retrieves its public signed update feed and, if you approve an available update, its package from GitHub Releases. These requests do not include window pixels, window metadata, filenames, shortcut settings, or other Fuwa content.

## Data Fuwa processes

On macOS, when you choose or pin a window, or pin a screen region, Fuwa uses Apple's ScreenCaptureKit and window-list APIs to process:

- small preview images of windows shown in the window picker, pixels from windows you pin, and pixels from a display rectangle you drag and pin;
- the source window's identifier, owning process, title, bounds, and capture state as needed to select and manage that pin;
- for a region pin, the display identifier and the rectangle you selected, so Fuwa can keep capturing that part of the screen;
- a temporary WindowServer and ScreenCaptureKit inventory of visible and live windows, including identifiers, owning processes and apps, bundle identifiers, bounds, layer, alpha, and capture availability, so Fuwa can distinguish the intended front window from overlays and keep a live source aligned;
- your configured shortcuts and local preferences described below.

A region pin shows whatever is visible inside the rectangle you selected, which can include more than one window. Window pixels, region pixels, and window metadata are used only on your computer to provide the requested feature. Fuwa does not transmit them. Fuwa does not record audio, keystrokes, clicks, or clipboard contents.

If you enable hold-to-hide, Fuwa checks the current modifier-key state while pins exist. It does not store a history of key presses or intercept keyboard events.

## Storage and retention

- On macOS, live frames are held only as needed to render a pin. A paused pin keeps its last complete frame in memory and never writes it to disk.
- Window-picker thumbnails are held only in memory, up to 24 images of at most 256 × 160 pixels. Leaving a row, refreshing or closing the picker clears the corresponding images. Lock, sleep, user switching, quitting, or detected Screen Recording revocation also clears them.
- Hover previews reuse the pin's captured picture, without starting another capture stream or saving a separate image to disk.
- Window inventories are transient snapshots. Fuwa does not persist or log them.
- Unpinning clears any retained frame.
- Locking the screen, sleeping the computer, switching users, or quitting Fuwa stops active mirroring immediately. On macOS, Screen Recording revocation also clears captured pixels when detected.
- Picture quality is kept in memory for the current pin only. Newly pinned windows start at original quality.
- Language, Dock visibility, pin, hide/show, and region-capture shortcuts, the hold-to-hide setting, and whether you have seen the guide or already been asked for Screen Recording permission are stored locally in system preferences. Selected frame rates are remembered by source app bundle identifier. The launch-at-login preference uses the macOS login-item service.
- If macOS cannot register that login item, Fuwa may write a user LaunchAgent at `~/Library/LaunchAgents/app.yuxino.fuwa.plist`. The plist contains the path of the Fuwa executable and the `--launched-at-login` argument so the app can start quietly. It does not contain window pixels, titles, or shortcuts. Turning Launch at Login off removes the plist.

Fuwa does not restore third-party window content after a privacy boundary. The updater may store a verified package temporarily while installing it and removes or replaces that staging data through the native Sparkle lifecycle. macOS may create diagnostic reports according to your system settings; Fuwa does not collect or transmit those reports.

## Permissions

### Screen Recording

Required to show window-picker thumbnails, capture windows you pin, and capture a screen region you pin. Fuwa requests it when you choose to allow it in Getting Started or first attempt to pin a window or region, not automatically at launch. After a previous request, Fuwa directs you to System Settings to manage the permission.

Fuwa does not request Accessibility, camera, microphone, Input Monitoring, Automation, Contacts, Location, or Photos access.

## Third parties

Fuwa contains no analytics SDKs. GitHub serves the public update feeds and packages; as with an ordinary HTTPS download, GitHub receives network metadata such as your IP address and request headers under its own privacy terms. Apple provides the macOS permission and launch-at-login services, governed by your operating-system settings and platform policies.

## Changes

Material changes to this policy will be recorded in the repository and reflected by the date above.

## Questions

Open a discussion or issue in the [Fuwa repository](https://github.com/yuxino/fuwa) for privacy questions. Do not include sensitive window content or private information in a public issue.

## 中文

最后更新：2026年12月8日

Fuwa 是本地优先的 macOS 工具，没有分析、广告、遥测或用户账号。只有在你明确选择「检查更新」之后，Fuwa 才会联网：它会获取公开的签名更新源，并在你同意安装可用更新时从 GitHub Releases 下载安装包。这些请求不包含窗口画面、窗口元数据、文件名、快捷键设置或其他 Fuwa 内容。

### Fuwa 处理的数据

在 macOS 上，当你选择或固定一个窗口，或固定一块屏幕区域时，Fuwa 使用 Apple 的 ScreenCaptureKit 和窗口列表 API 处理：

- 窗口选择器里的小预览图、你固定的窗口画面，以及你拖选并固定的显示器矩形里的画面；
- 为选择和管理该固定项所需的来源窗口标识、所属进程、标题、边界和捕获状态；
- 区域固定所需的显示器标识和你选中的矩形，以便继续捕获屏幕上的这一块；
- 一份临时的 WindowServer 与 ScreenCaptureKit 清单，包含可见和正在活动的窗口的标识、所属进程和应用、Bundle Identifier、边界、层级、透明度和是否可捕获，用来区分目标前台窗口与叠层，并让实时来源保持对齐；
- 下文所述的快捷键和本地偏好。

区域固定会显示你选中矩形里可见的内容，其中可能不止一个窗口。窗口画面、区域画面和窗口元数据只在你的电脑上用于完成你请求的功能。Fuwa 不会上传它们。Fuwa 不录制音频、按键、点击或剪贴板内容。

如果开启按住隐藏，Fuwa 会在存在固定项时读取当前修饰键状态。它不保存按键历史，也不拦截键盘事件。

### 存储与保留

- 在 macOS 上，实时画面只在渲染固定项所需的时间内留在内存中。暂停的固定项把最后一帧完整画面留在内存里，不会写入磁盘。
- 窗口选择器缩略图只保存在内存中，最多 24 张，每张不超过 256 × 160 像素。离开某一行、刷新或关闭选择器会清除对应图像。锁屏、睡眠、切换用户、退出，或检测到屏幕录制权限被撤销时也会清除。
- 悬停预览复用固定项已捕获的画面，不会另开捕获流，也不会把单独的图像存到磁盘。
- 窗口清单是临时快照。Fuwa 不保存也不记录它们。
- 取消固定会清除保留的画面。
- 锁屏、电脑睡眠、切换用户或退出 Fuwa 会立即停止正在进行的镜像。在 macOS 上，检测到屏幕录制权限被撤销时也会清除已捕获的像素。
- 画面清晰度只保存在当前固定项的内存中。新固定的窗口从原始清晰度开始。
- 语言、程序坞可见性、固定、显示／隐藏和区域捕获快捷键、按住隐藏设置，以及是否已看过使用指南或已请求过屏幕录制权限，都保存在本机系统偏好中。所选帧率按来源应用的 Bundle Identifier 记住。开机启动偏好使用 macOS 登录项服务。
- 如果 macOS 无法注册该登录项，Fuwa 可能会在 `~/Library/LaunchAgents/app.yuxino.fuwa.plist` 写入用户级 LaunchAgent。这个 plist 包含 Fuwa 可执行文件的路径和 `--launched-at-login` 参数，以便安静启动。它不包含窗口画面、标题或快捷键。关闭开机启动会删除该 plist。

经过隐私边界后，Fuwa 不会恢复第三方窗口内容。更新程序在安装期间可能临时保存已校验的安装包，并按 Sparkle 的原生流程删除或替换这些暂存数据。macOS 可能按你的系统设置生成诊断报告；Fuwa 不收集也不发送这些报告。

### 权限

#### 屏幕录制

用于显示窗口选择器缩略图、捕获你固定的窗口，以及捕获你固定的屏幕区域。Fuwa 在你于使用指南中选择允许，或第一次尝试固定窗口或区域时才请求该权限，不会在启动时自动请求。已经请求过之后，Fuwa 会引导你到系统设置中管理该权限。

Fuwa 不请求辅助功能、相机、麦克风、输入监视、自动化、通讯录、定位或照片权限。

### 第三方

Fuwa 不包含分析 SDK。GitHub 提供公开的更新源和安装包；与普通的 HTTPS 下载一样，GitHub 会按其自身隐私条款收到你的 IP 地址和请求头等网络元数据。Apple 提供 macOS 权限和登录项服务，受你的操作系统设置和平台政策约束。

### 变更

本说明的实质性变更会记录在仓库中，并反映在上方日期。

### 问题

隐私问题请在 [Fuwa 仓库](https://github.com/yuxino/fuwa) 开讨论或 issue。请不要在公开 issue 中包含敏感的窗口内容或私人信息。
