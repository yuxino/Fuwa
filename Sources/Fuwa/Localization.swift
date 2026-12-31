import Foundation
import FuwaCore

enum FuwaLanguage: String, CaseIterable, Sendable {
    case english, simplifiedChinese, traditionalChinese, japanese, korean, french, german

    var nativeName: String {
        switch self {
        case .english: "English"
        case .simplifiedChinese: "简体中文"
        case .traditionalChinese: "繁體中文"
        case .japanese: "日本語"
        case .korean: "한국어"
        case .french: "Français"
        case .german: "Deutsch"
        }
    }

    var localeIdentifier: String {
        switch self {
        case .english: "en"
        case .simplifiedChinese: "zh-Hans"
        case .traditionalChinese: "zh-Hant"
        case .japanese: "ja"
        case .korean: "ko"
        case .french: "fr"
        case .german: "de"
        }
    }

    static func automatic(preferredLanguages: [String] = Locale.preferredLanguages) -> Self {
        for identifier in preferredLanguages {
            let parts = identifier.lowercased().replacingOccurrences(of: "_", with: "-").split(separator: "-")
            switch parts.first {
            case "zh":
                if parts.contains("hant") { return .traditionalChinese }
                if parts.contains("hans") { return .simplifiedChinese }
                return parts.contains(where: { ["tw", "hk", "mo"].contains($0) })
                    ? .traditionalChinese : .simplifiedChinese
            case "en": return .english
            case "ja": return .japanese
            case "ko": return .korean
            case "fr": return .french
            case "de": return .german
            case "yue": return .traditionalChinese
            default: continue
            }
        }
        return .english
    }
}

enum FuwaLanguagePreference: String, CaseIterable, Sendable {
    // Keep existing saved values stable when adding languages.
    case system, english, simplifiedChinese, traditionalChinese, japanese, korean, french, german

    var resolved: FuwaLanguage {
        switch self {
        case .system: .automatic()
        case .english: .english
        case .simplifiedChinese: .simplifiedChinese
        case .traditionalChinese: .traditionalChinese
        case .japanese: .japanese
        case .korean: .korean
        case .french: .french
        case .german: .german
        }
    }
}

enum FuwaString: String, CaseIterable, Sendable {
    case appName
    case language
    case systemLanguage
    case showControls
    case chooseWindow
    case searchWindows
    case refreshWindows
    case noWindowsFound
    case pickerPin, pickerPinned, pickerKeyboardHelp, optionOn, optionOff
    case replaceSource, replaceSourceHelp, replaceSourceTitle, replaceSourceConfirm, replaceSourceKeyboardHelp
    case pinShortcutAction, visibilityShortcutAction
    case windowExample, regionExample, frontShortcutHint, moreActions
    case lockReference, unlockReference, lockReferenceHelp, lockedReference
    case openFuwa
    case emptyTitle
    case removeExplanation
    case manageWindows
    case appTagline
    case pinFrontWindow
    case pins
    case noPinsBody
    case live
    case starting
    case resolving
    case frozen
    case sourceClosed
    case captureInterrupted
    case failed
    case stopping
    case freeze
    case freezeNote
    case resume
    case resumeNote
    case unpin
    case clearAll
    case hideAllPins, showAllPins, pinsHiddenNote, hidden, pictureIdle, pictureIdleNote
    case visibilityShortcut, visibilityShortcutNote, visibilityShortcutInactive
    case pictureOptions, visibilityOptions, performanceOptions, closeControls, pinShortcut, restoringPicture
    case pinOptions, pinOptionsNote, presentationMode, followOriginal, referenceWindow, presentationModeHelp, referenceInstructions
    case chooseArea, resetArea, cropInstructions, cropAreaHelp, fullWindow, selectedArea
    case showInSpaces, allSpaces, currentSpace, spaceScopeHelp
    case onlyWhenAppActive, activeApplication, applicationScopeHelp, noApplicationsAvailable
    case frameRate, frameRateValue, frameRateHelp, reduceRateWhenIdle, reduceRateWhenIdleHelp
    case notifyWhenIdle, notifyWhenIdleHelp, notifyWhenIdleNote, reduceRateWhenIdleNote
    case openSourceApplication, openSourceApplicationHelp, hoverPreview, hoverPreviewHelp, opacity, opacityHelp
    case referenceSize, referenceSizeSmall, referenceSizeMedium, referenceSizeLarge
    case holdToHide, holdToHideNote
    case gettingStarted, guideTitle, guideIntroduction
    case allowScreenRecording
    case guidePermissionTitle, guidePermissionBody, guideChooseTitle, guideChooseBody
    case guideReferenceTitle, guideReferenceBody, guideDone, guideLater, guideReturnHint
    case arrangeReferences, arrangeTopLeft, arrangeTopRight, arrangeBottomLeft, arrangeBottomRight
    case referenceBoards, groupReferences, boardSideBySide, boardMainAndStack, boardStackAndMain, boardGrid
    case undoBoardChange, redoBoardChange
    case settings
    case general
    case keyboardShortcuts, startupAndDock, rechooseArea, captureArea
    case permissions
    case screenRecording
    case ready
    case permissionNeeded
    case permissionUnknown
    case permissionNotEnabled
    case openSettings
    case screenRecordingNote
    case keepInDock
    case keepInDockNote
    case captureQuality
    case captureQualityNote
    case captureQualityHelp
    case qualityNative
    case qualityLower
    case qualityHigher
    case launchAtLogin
    case launchAtLoginApproval
    case openLoginItems
    case shortcut
    case shortcutNote
    case shortcutInactive
    case recordShortcut
    case pressShortcut
    case shortcutConflict
    case shortcutFailed
    case invalidShortcut
    case softwareUpdate
    case checkForUpdates
    case checkingForUpdates
    case upToDate
    case updateAvailable
    case downloadUpdate
    case downloadingUpdate
    case extractingUpdate
    case readyToInstall
    case restartAndUpdate
    case installingUpdate
    case updateCancelled
    case updateFailedMessage
    case retryUpdate
    case releaseNotes
    case openReleasePage
    case releaseRecoveryHint
    case viewLatestRelease
    case viewLatestReleaseHint
    case about
    case quit
    case version
    case dismiss
    case cancel
    case statusPinned
    case statusNoPins
    case permissionAttention
    case pinCountOne, pinCountMany
    case errorUnavailable, errorPinIntentUnavailable, errorShortcutStart, errorShortcutRegister
    case errorLoginUnavailable, errorLoginRegistrationFailed, errorPinMissing, errorPinCancelled, errorPinLimit, errorRecordingRevoked
    case errorInventory, errorNoEligibleWindow, errorRecordingDenied, errorShareableContent
    case errorSourceClosed, errorNotShareable
    case errorPinState, errorCaptureStart, errorCaptureInterrupted, errorCaptureInterruptedKept, errorCaptureStopped
    case errorCaptureResume, errorFreeze, errorFrameMissing, errorDisplayInventory, errorUnknown
    case selectRegion, regionShortcut, regionShortcutNote, regionOverlayInstructions
    case regionPin, regionDisplayTitle, cornerRadius, cornerRadiusHelp, referenceScale, referenceScaleHelp, alwaysOnTop, alwaysOnTopHelp
    case errorRegionDisplayUnavailable, errorRegionSelectionInvalid
}
struct FuwaCopy: Sendable {
    let language: FuwaLanguage

    init(language: FuwaLanguage = .automatic()) {
        self.language = language
    }

    private var translations: [FuwaString: String] {
        switch language {
        case .english: Self.completeEnglish
        case .simplifiedChinese: Self.completeSimplifiedChinese
        case .traditionalChinese: Self.completeTraditionalChinese
        case .japanese: Self.completeJapanese
        case .korean: Self.completeKorean
        case .french: Self.completeFrench
        case .german: Self.completeGerman
        }
    }

    // Build the combined dictionaries once rather than allocating during every view update.
    private static let completeEnglish = complete(english, language: .english)
    private static let completeSimplifiedChinese = complete(simplifiedChinese, language: .simplifiedChinese)
    private static let completeTraditionalChinese = complete(traditionalChinese, language: .traditionalChinese)
    private static let completeJapanese = complete(japanese, language: .japanese)
    private static let completeKorean = complete(korean, language: .korean)
    private static let completeFrench = complete(french, language: .french)
    private static let completeGerman = complete(german, language: .german)

    private static func complete(_ base: [FuwaString: String], language: FuwaLanguage) -> [FuwaString: String] {
        base.merging(referenceTranslations(language)) { _, new in new }
            .merging(settingsInteractionTranslations(language)) { _, new in new }
            .merging(pinInteractionTranslations(language)) { _, new in new }
            .merging(referenceConvenienceTranslations(language)) { _, new in new }
            .merging(gettingStartedTranslations(language)) { _, new in new }
            .merging(regionCaptureTranslations(language)) { _, new in new }
            .merging(referenceBoardTranslations(language)) { _, new in new }
    }

    func hasTranslation(for key: FuwaString) -> Bool { translations[key] != nil }

    func text(_ key: FuwaString) -> String { translations[key] ?? key.rawValue }

    func formatted(_ key: FuwaString, values: [String: String]) -> String {
        values.reduce(text(key)) { result, value in
            result.replacingOccurrences(of: "{\(value.key)}", with: value.value)
        }
    }

    func pinsCount(_ count: Int) -> String {
        formatted(count == 1 ? .pinCountOne : .pinCountMany, values: ["count": String(count)])
    }

    func captureQualityLabel(_ quality: CaptureQuality) -> String {
        quality == .native ? text(.qualityNative) : "\(quality.percentage)%"
    }

    private static let english: [FuwaString: String] = [
        .language: "Language",
        .systemLanguage: "Follow System",
        .appName: "Fuwa",
        .showControls: "Show Floating Controls",
        .chooseWindow: "Choose a Window",
        .searchWindows: "Search apps and windows",
        .refreshWindows: "Refresh Windows",
        .noWindowsFound: "No matching windows. Open a window, then refresh.",
        .openFuwa: "Open Fuwa",
        .emptyTitle: "No pinned windows",
        .removeExplanation: "Removing a pin leaves the original window open.",
        .manageWindows: "Your windows",
        .appTagline: "Keep a window’s picture on top while you use other apps.",
        .pinFrontWindow: "Pin Front Window",
        .pins: "Pins",
        .noPinsBody: "Open a reference or tutorial window, then press the shortcut to keep it on top.",
        .live: "Live",
        .starting: "Starting…",
        .resolving: "Finding window…",
        .frozen: "Paused",
        .sourceClosed: "Source closed",
        .captureInterrupted: "Capture paused",
        .failed: "Failed",
        .stopping: "Removing…",
        .freeze: "Pause Picture",
        .freezeNote: "Pause only this floating picture. Videos and tasks in the original window keep running.",
        .resume: "Resume",
        .resumeNote: "Show the latest picture from the original window again.",
        .unpin: "Unpin",
        .clearAll: "Unpin All",
        .settings: "Settings",
        .general: "General",
        .permissions: "Permissions",
        .screenRecording: "Screen Recording",
        .ready: "Allowed",
        .permissionNeeded: "Permission needed",
        .permissionUnknown: "Not used yet",
        .permissionNotEnabled: "Not enabled",
        .openSettings: "Open Settings",
        .screenRecordingNote: "Fuwa uses this permission to read the window you pin. Pictures are processed on this Mac and are not uploaded.",
        .keepInDock: "Keep in Dock",
        .keepInDockNote: "When on, Fuwa appears in the Dock. When off, you can still open it from the Fuwa icon in the menu bar at the top of the screen.",
        .captureQuality: "Picture Quality",
        .captureQualityNote: "Adjust the picture quality of this pinned window.",
        .captureQualityHelp: "New pictures start at 100%. Drag left to use less memory; text may become blurry. This changes only this picture. If it is paused, click Resume first.",
        .qualityNative: "Original (100%)",
        .qualityLower: "Less memory",
        .qualityHigher: "Clearer picture",
        .launchAtLogin: "Launch at Login",
        .launchAtLoginApproval: "Approve Fuwa in System Settings → General → Login Items.",
        .openLoginItems: "Open Login Items",
        .shortcut: "Global Shortcut",
        .shortcutNote: "Point at a floating picture and press this shortcut to unpin it. Elsewhere, it pins the window you are using, or unpins it if already pinned.",
        .shortcutInactive: "This shortcut is unavailable. Click Change and press a new key combination.",
        .recordShortcut: "Change",
        .pressShortcut: "Press a new shortcut…",
        .shortcutConflict: "That shortcut is already used. The previous shortcut is still active.",
        .shortcutFailed: "The shortcut could not be changed. The previous shortcut is still active.",
        .invalidShortcut: "Include Command, Option, or Control with a key.",
        .softwareUpdate: "Software Update",
        .checkForUpdates: "Check for Updates",
        .checkingForUpdates: "Checking for updates…",
        .upToDate: "Fuwa is up to date.",
        .updateAvailable: "A new Fuwa version is available.",
        .downloadUpdate: "Download Update",
        .downloadingUpdate: "Downloading update…",
        .extractingUpdate: "Verifying and extracting update…",
        .readyToInstall: "The verified update is ready.",
        .restartAndUpdate: "Restart and Complete Update",
        .installingUpdate: "Installing update…",
        .updateCancelled: "Update cancelled. You can try again.",
        .updateFailedMessage: "The update could not be verified or completed. Fuwa was not changed.",
        .retryUpdate: "Try Again",
        .releaseNotes: "Release Notes",
        .openReleasePage: "Open GitHub Releases",
        .releaseRecoveryHint: "If updating keeps failing, open the download page and install the new version yourself.",
        .viewLatestRelease: "View Latest Release",
        .viewLatestReleaseHint: "Opens the latest Fuwa release in your browser.",
        .about: "About Fuwa",
        .quit: "Quit Fuwa",
        .version: "Version",
        .dismiss: "Dismiss",
        .cancel: "Cancel",
        .statusPinned: "Fuwa has pinned windows",
        .statusNoPins: "Fuwa, no pinned windows",
        .permissionAttention: "Permission needs attention",
        .errorUnavailable: "Fuwa is temporarily unavailable. Try again.",
        .errorPinIntentUnavailable: "Reopen Fuwa while the target window is still visible, then try again.",
        .errorShortcutStart: "Fuwa could not start the global shortcut ({code}).",
        .errorShortcutRegister: "Fuwa could not register {shortcut} ({code}). It may conflict with another app.",
        .errorLoginUnavailable: "Launch at Login is unavailable for this copy. Move Fuwa to Applications and try again.",
        .errorPinMissing: "This pinned window is no longer available.",
        .errorPinCancelled: "The pin operation was cancelled.",
        .errorPinLimit: "Fuwa can pin up to {count} windows. Remove one before adding another.",
        .errorRecordingRevoked: "Screen Recording isn’t allowed. Fuwa has stopped capturing and cleared the images.",
        .errorInventory: "Fuwa cannot read the current window list right now.",
        .errorNoEligibleWindow: "No pinnable window is visible in front.",
        .errorRecordingDenied: "Enable Screen Recording permission before Fuwa can pin this window.",
        .errorShareableContent: "macOS did not provide a capturable window list. Try again.",
        .errorSourceClosed: "The front window closed before capture began.",
        .errorNotShareable: "This window is visible, but macOS does not allow it to be captured.",
        .errorPinState: "This pinned window changed state. Try again.",
        .errorCaptureStart: "Fuwa could not start capturing this window.",
        .errorCaptureInterrupted: "Capture stopped while Fuwa was starting it.",
        .errorCaptureInterruptedKept: "Capture was interrupted. The last complete frame is preserved.",
        .errorCaptureStopped: "Window capture stopped, so Fuwa stopped displaying that frame.",
        .errorCaptureResume: "No new picture arrived. Fuwa kept the previous one.",
        .errorFreeze: "Fuwa could not preserve the last frame.",
        .errorFrameMissing: "No complete picture is available to pause yet.",
        .errorDisplayInventory: "Fuwa cannot read the current windows or display arrangement right now.",
        .errorUnknown: "Fuwa could not complete this action. Try again.",
        .pinCountOne: "{count} pin",
        .pinCountMany: "{count} pins",
    ]

    private static let simplifiedChinese: [FuwaString: String] = [
        .language: "语言",
        .systemLanguage: "跟随系统",
        .appName: "Fuwa",
        .showControls: "显示浮窗控制面板",
        .chooseWindow: "选择窗口",
        .searchWindows: "搜索应用名或窗口标题",
        .refreshWindows: "刷新窗口列表",
        .noWindowsFound: "没有匹配的窗口。试试其他关键词，或打开窗口后刷新列表。",
        .openFuwa: "打开 Fuwa",
        .emptyTitle: "还没有置顶窗口",
        .removeExplanation: "取消置顶不会关闭原窗口。",
        .manageWindows: "置顶列表",
        .appTagline: "选个窗口或框出一块区域，切换应用时也能看到它。",
        .pinFrontWindow: "置顶当前窗口",
        .pins: "已置顶",
        .noPinsBody: "打开图片、文档或教程，按快捷键置顶当前窗口。",
        .live: "实时画面",
        .starting: "正在启动…",
        .resolving: "正在查找窗口…",
        .frozen: "已暂停",
        .sourceClosed: "来源已关闭",
        .captureInterrupted: "画面更新中断",
        .failed: "失败",
        .stopping: "正在取消置顶…",
        .freeze: "暂停画面",
        .freezeNote: "只暂停浮窗画面，原应用中的视频和任务会继续运行。",
        .resume: "恢复实时画面",
        .resumeNote: "从当前画面继续更新。",
        .unpin: "取消置顶",
        .clearAll: "全部取消置顶",
        .settings: "设置",
        .general: "通用",
        .permissions: "权限",
        .screenRecording: "屏幕录制",
        .ready: "已授权",
        .permissionNeeded: "需要授权",
        .permissionUnknown: "尚未使用",
        .permissionNotEnabled: "未开启",
        .openSettings: "打开系统设置",
        .screenRecordingNote: "Fuwa 需要此权限来显示窗口或屏幕区域的实时画面。画面只在这台 Mac 上处理，不会上传。",
        .keepInDock: "在 Dock 中显示 Fuwa",
        .keepInDockNote: "关闭后，仍可点菜单栏里的 Fuwa 图标打开主窗口。",
        .captureQuality: "画面清晰度",
        .captureQualityNote: "调整这个浮窗的清晰度。",
        .captureQualityHelp: "新浮窗的清晰度默认为 100%。向左拖动可减少内存占用，但文字可能变模糊。只影响当前浮窗。画面已暂停时，请先点「恢复实时画面」。",
        .qualityNative: "原始（100%）",
        .qualityLower: "更省内存",
        .qualityHigher: "更清晰",
        .launchAtLogin: "登录时启动",
        .launchAtLoginApproval: "请在「系统设置 → 通用 → 登录项」中允许 Fuwa 在登录时启动。",
        .openLoginItems: "打开登录项",
        .shortcut: "全局快捷键",
        .shortcutNote: "按一次置顶当前窗口，再按一次取消置顶。指针停在浮窗上时，按此键会取消该浮窗的置顶。",
        .shortcutInactive: "快捷键不可用。点「更改」后按下新的组合键。",
        .recordShortcut: "更改",
        .pressShortcut: "请按下新的快捷键…",
        .shortcutConflict: "这组快捷键已被占用，仍使用原来的快捷键。",
        .shortcutFailed: "无法更改快捷键，仍使用原来的快捷键。",
        .invalidShortcut: "请按住 Command、Option 或 Control，再按一个键。",
        .softwareUpdate: "软件更新",
        .checkForUpdates: "检查更新",
        .checkingForUpdates: "正在检查更新…",
        .upToDate: "Fuwa 已是最新版本。",
        .updateAvailable: "Fuwa 有新版本可用。",
        .downloadUpdate: "下载更新",
        .downloadingUpdate: "正在下载更新…",
        .extractingUpdate: "正在验证并解压更新…",
        .readyToInstall: "更新已通过验证，可以安装。",
        .restartAndUpdate: "重启 Fuwa 并更新",
        .installingUpdate: "正在安装更新…",
        .updateCancelled: "已取消更新，可以重试。",
        .updateFailedMessage: "验证或安装更新失败。Fuwa 仍是原来的版本。",
        .retryUpdate: "重试",
        .releaseNotes: "版本说明",
        .openReleasePage: "打开 GitHub Releases",
        .releaseRecoveryHint: "如果多次更新失败，请到下载页手动下载安装包。",
        .viewLatestRelease: "查看最新版本",
        .viewLatestReleaseHint: "在浏览器中打开 Fuwa 最新版本的发布页。",
        .about: "关于 Fuwa",
        .quit: "退出 Fuwa",
        .version: "版本",
        .dismiss: "关闭",
        .cancel: "取消",
        .statusPinned: "Fuwa，已有置顶窗口",
        .statusNoPins: "Fuwa，暂无置顶窗口",
        .permissionAttention: "请检查屏幕录制权限",
        .errorUnavailable: "Fuwa 暂时不可用，请再试一次。",
        .errorPinIntentUnavailable: "请让目标窗口保持可见，重新打开 Fuwa 后再试。",
        .errorShortcutStart: "Fuwa 无法启用全局快捷键（{code}）。",
        .errorShortcutRegister: "无法注册快捷键 {shortcut}（{code}），可能与其他应用冲突。",
        .errorLoginUnavailable: "无法设置登录时启动。请先将 Fuwa 移到「应用程序」文件夹再试。",
        .errorPinMissing: "这个浮窗已不存在。",
        .errorPinCancelled: "已取消本次置顶操作。",
        .errorPinLimit: "同时最多可置顶 {count} 个窗口或区域。请先取消其中一项的置顶。",
        .errorRecordingRevoked: "未获屏幕录制权限，Fuwa 已停止捕捉并清除画面。",
        .errorInventory: "Fuwa 暂时无法读取窗口列表。",
        .errorNoEligibleWindow: "没有可置顶的窗口。请先切到要置顶的窗口。",
        .errorRecordingDenied: "请先允许 Fuwa 录制屏幕，再试一次。",
        .errorShareableContent: "暂时无法从 macOS 获取可捕捉的窗口列表，请重试。",
        .errorSourceClosed: "开始捕捉画面前，原窗口已关闭。",
        .errorNotShareable: "macOS 不允许捕捉这个窗口的画面。",
        .errorPinState: "浮窗状态已变化，请重试。",
        .errorCaptureStart: "Fuwa 无法开始捕捉画面。",
        .errorCaptureInterrupted: "开始捕捉画面时发生中断。",
        .errorCaptureInterruptedKept: "画面更新中断，已保留最后一帧完整画面。",
        .errorCaptureStopped: "捕捉已停止，Fuwa 已清除这个浮窗的画面。",
        .errorCaptureResume: "还没收到新画面，已保留上一帧。",
        .errorFreeze: "Fuwa 无法保留最后一帧画面。",
        .errorFrameMissing: "还没有完整画面可供暂停。",
        .errorDisplayInventory: "Fuwa 暂时无法读取窗口或显示器信息。",
        .errorUnknown: "Fuwa 无法完成这次操作，请再试一次。",
        .pinCountOne: "已置顶 {count} 项",
        .pinCountMany: "已置顶 {count} 项",
    ]
}
