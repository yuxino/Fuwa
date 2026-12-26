# Fuwa Privacy Policy

[English](#english) · [中文](#中文)

## English

Updated December 26, 2026

Fuwa processes window and screen images on your Mac. It never uploads them or saves them to a file. There are no user accounts, ads, analytics SDKs or telemetry. The app contacts GitHub for updates when you ask it to.

### Permissions and capture

Fuwa uses **Screen Recording** to show thumbnails in the window picker and display the windows, screen regions or whole displays you pin. You can choose to grant access in Getting Started, the main window, the picker or Settings. If Fuwa has no record of a previous request or grant, it asks when you first try to pin a window or region. Launching Fuwa alone does not request access.

If macOS denies capture, Fuwa stops requesting thumbnails and clears captured images. Once Fuwa has detected a grant, it remembers that even if you revoke access while Fuwa is closed. The next time you choose a window or region without access, Fuwa shows you how to restore it in System Settings.

Fuwa does not request Accessibility, camera, microphone, Input Monitoring, Automation, Contacts, Location or Photos access. It does not record audio, keystrokes, clicks or clipboard contents. If you turn on hold-to-hide, Fuwa checks which modifier keys are down while pins exist. It neither saves a history of key presses nor intercepts those keyboard events.

The window picker and live views use ScreenCaptureKit and macOS window-list APIs. Fuwa processes the following data locally.

- **Window selection and tracking.** Temporary snapshots include window identifiers and titles, owning processes and applications, bundle identifiers, bounds, layer, opacity and capture availability. Fuwa uses them to identify the active window, distinguish overlays and keep the view aligned. It does not save or log this inventory.
- **Window pins.** Fuwa reads frames from the window you choose. A crop follows that window. Switching to a reference or locking its position uses the same Screen Recording permission. Clicks on a locked reference pass through to the window underneath. Fuwa does not forward input to the source app.
- **Changing the source.** If you close a window, Fuwa never picks another one by title. You choose the replacement with **Change Source**. A crop shows the same relative area of the new window, which may contain different information. Check the new view before sharing your screen.
- **Screen regions and whole displays.** Fuwa uses the display identifier and selected rectangle. While selecting a region, `⌘A` selects the whole display under the pointer. Capture of that selection starts only after you press Return. Esc cancels. Check for private content before confirming. New windows and notifications can also appear in that area during capture. To keep a specific window in view, pin that window and crop it.

### What remains in memory

- Live frames are held as needed for display. A paused view keeps its last frame in memory. Closing the source window can leave the last frame visible. Unpin the view to clear it.
- Hover previews reuse the same capture stream. The picker retains at most 24 thumbnails of up to 256 × 160 pixels each. Removing a row from the active list releases its thumbnail. Refreshing or closing the picker clears the cache.
- Locking the screen, putting the display or Mac to sleep, switching users or quitting Fuwa stops mirroring and clears captured pictures and thumbnails. Detecting revoked Screen Recording access also clears them. Fuwa does not restore the views automatically.

### Preferences on your Mac

System preferences store the language, Dock visibility, three shortcuts, hold-to-hide setting and whether you have seen the guide. Fuwa also remembers whether it has requested Screen Recording or detected a refusal, and whether it has ever seen access granted. It checks current access with macOS before capture. Frame rates are remembered by source app bundle identifier. Picture quality applies only to the current pin and starts at 100% for new pins.

Launch at Login uses the macOS login-item service. If registration fails, Fuwa may write a LaunchAgent at `~/Library/LaunchAgents/app.yuxino.fuwa.plist`. It includes the executable path and `--launched-at-login` argument, with no window images, titles or shortcuts. Turning off Launch at Login removes that file.

### Updates and external services

**Check for Updates** retrieves a signed update feed from GitHub Releases. If you approve the download, Sparkle retrieves the package and temporarily stages it for verification and installation. You decide when to restart. These requests do not include captured content, window titles, filenames, shortcut choices or other Fuwa preferences. Opening a release page launches your browser.

GitHub receives ordinary network information such as your IP address and request headers under its own privacy terms. Apple provides macOS permissions and login services. macOS may create diagnostic reports according to your system settings. Fuwa does not collect or send them.

Material changes to this policy are recorded here with a new date. For general questions, [open an issue](https://github.com/yuxino/fuwa/issues) without private content. For a possible disclosure of window content, follow the [security reporting instructions](../.github/SECURITY.md).

## 中文

更新于 2026 年 12 月 26 日

Fuwa 在你的 Mac 上处理窗口和屏幕画面，不会上传或存成文件。应用没有用户账号、广告、分析 SDK 或遥测。只有在你主动检查更新时，Fuwa 才会连接 GitHub 获取更新信息。

### 权限和画面来源

选窗缩略图、置顶窗口、屏幕区域和整块显示器都需要「屏幕录制」权限。你可以在「使用指南」、主窗口、选窗列表或「设置」里授权。如果 Fuwa 没有申请或授权记录，首次置顶窗口或区域时会提示授权。单独启动 Fuwa 不会弹出授权请求。

如果 macOS 拒绝捕捉，Fuwa 会停止请求其余窗口的缩略图并清除已捕捉的画面。只要 Fuwa 检测到过授权，即使你在它退出后撤销权限，下次选择窗口或区域时，它也会引导你到系统设置中恢复权限。

Fuwa 不会请求辅助功能、相机、麦克风、输入监控、自动化、通讯录、定位或照片权限，也不记录音频、按键、点击或剪贴板内容。如果开启了「按住 ⌃⌥ 暂时隐藏浮窗」，有置顶项时 Fuwa 会检查当前按下了哪些修饰键。它不会保存按键历史或拦截这些按键。

Fuwa 通过 ScreenCaptureKit 和 macOS 窗口列表接口，在本机处理以下数据。

- **选窗和跟踪**。临时窗口清单包含窗口标识和标题、所属进程和应用、应用标识、窗口位置和大小、层级、不透明度及能否捕捉等信息。Fuwa 据此识别当前窗口、区分叠加层并对齐画面。窗口清单不会保存或写入日志。
- **置顶窗口**。Fuwa 读取你选择的窗口画面。裁剪范围会跟随该窗口。切换到独立参考窗或锁定参考窗都沿用「屏幕录制」权限。锁定后，点击会穿透到下方窗口。Fuwa 不会向来源应用转发输入。
- **更换来源**。关闭原窗口后，Fuwa 不会自动切换到同名窗口。你可以点「更换来源」自行选择新窗口。裁剪范围会按新窗口的大小调整，选区内的内容可能不同。共享屏幕前，请先检查浮窗里显示的内容。
- **置顶屏幕区域或整屏**。Fuwa 使用显示器标识和选区位置。框选时按 `⌘A` 会选中指针所在的整块屏幕。按回车确认后才开始捕捉所选区域，按 Esc 可取消。确认前请先检查画面中的私人内容。捕捉期间，出现在该区域的新窗口和通知也可能进入画面。如果只想跟踪某个窗口，建议先置顶该窗口，再裁剪画面。

### 内存中的画面

- 实时画面按显示需要保留。暂停时，最后一帧会留在内存里。关闭原窗口后，最后一帧仍可能可见。取消置顶即可清除。
- 悬停预览复用已有的捕捉数据。选窗列表最多在内存中保留 24 张缩略图，每张最大 256 × 160 像素。某行从当前列表移除时，对应的缩略图会释放。刷新或关闭列表会清空缓存。
- 锁屏、显示器或电脑睡眠、切换用户或退出 Fuwa 时，应用会停止捕捉并清除画面和缩略图。检测到录屏权限被撤销时也会清除。之后不会自动恢复这些画面。

### 本机偏好设置

系统偏好设置会记录语言、是否显示 Dock 图标、三组快捷键、是否启用按住隐藏和是否看过使用指南。Fuwa 还会记住是否申请过录屏权限或收到过拒绝，以及是否曾检测到授权。每次捕捉前，Fuwa 都会向 macOS 确认当前权限。帧率按来源应用标识记忆。画面清晰度只对当前浮窗有效，新浮窗默认使用 100%。

登录时启动使用 macOS 的登录项服务。注册失败时，Fuwa 可能会在 `~/Library/LaunchAgents/app.yuxino.fuwa.plist` 写入启动配置。文件包含可执行文件路径和 `--launched-at-login` 参数，不含窗口画面、标题或快捷键。关闭登录时启动后，Fuwa 会移除该文件。

### 更新与外部服务

点击「检查更新」后，Fuwa 会从 GitHub Releases 获取带签名的更新信息。你同意下载后，Sparkle 才会下载安装包并临时存放在本机，以便验证和安装。何时重启由你决定。请求中不包含画面、窗口标题、文件名、快捷键或其他 Fuwa 偏好设置。选择查看发布页会打开浏览器。

GitHub 会收到 IP 地址、请求头等常规网络信息，按其隐私条款处理。Apple 提供 macOS 权限和登录项服务。macOS 可能根据系统设置生成诊断报告，Fuwa 不收集或发送这些报告。

本说明如有实质变更，会在此记录并更新日期。一般问题可通过 [GitHub Issues](https://github.com/yuxino/fuwa/issues) 反馈，请勿附上私人内容。如果涉及窗口内容泄露，请按[安全报告说明](../.github/SECURITY.md)私下联系。
