import AppKit
import FuwaCore

@MainActor
final class StatusBarController: NSObject, NSMenuDelegate {
    private let model: AppModel
    private let statusItem: NSStatusItem?
    private let menu = NSMenu()
    private let onWillShowMenu: @MainActor () -> Void
    private let onDidCloseMenu: @MainActor () -> Void
    private var menuSession: UUID?

    init(model: AppModel,
         statusItem: NSStatusItem? = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength),
         onWillShowMenu: @escaping @MainActor () -> Void = {},
         onDidCloseMenu: @escaping @MainActor () -> Void = {}) {
        self.model = model
        self.statusItem = statusItem
        self.onWillShowMenu = onWillShowMenu
        self.onDidCloseMenu = onDidCloseMenu
        super.init()
        menu.delegate = self
        menu.autoenablesItems = false
        menu.minimumWidth = 240
        statusItem?.menu = menu
        statusItem?.button?.imagePosition = .imageLeading
        model.onStatusPresentationChanged = { [weak self] in self?.refreshStatusItem() }
        refreshStatusItem()
    }

    func invalidate() {
        menu.cancelTracking()
        menu.delegate = nil
        menuSession = nil
        onDidCloseMenu()
        model.onStatusPresentationChanged = nil
        if let statusItem {
            statusItem.menu = nil
            NSStatusBar.system.removeStatusItem(statusItem)
        }
    }

    private func refreshStatusItem() {
        guard let button = statusItem?.button else { return }
        let hasPins = !model.pins.isEmpty
        let attention = model.notice?.kind == .error || model.hasPermissionWarning
        let symbol = hasPins && model.arePinsHidden ? "eye.slash" : hasPins ? "pin.fill" : "pin"
        let image = NSImage(systemSymbolName: attention ? "exclamationmark.circle" : symbol,
                            accessibilityDescription: model.statusItemAccessibilityLabel)
        image?.isTemplate = true
        button.image = image
        button.title = hasPins ? " \(model.pins.count)" : ""
        button.font = .monospacedDigitSystemFont(ofSize: 12, weight: .medium)
        button.toolTip = model.notice?.message ?? "\(model.copy.text(.appName)) · \(model.shortcutIsActive ? model.shortcut.displayString : model.copy.text(.shortcutInactive))"
        if hasPins && model.arePinsHidden && model.notice == nil {
            button.toolTip = model.copy.text(.pinsHiddenNote)
        }
        button.setAccessibilityLabel(model.statusItemAccessibilityLabel)
        button.setAccessibilityHelp(model.copy.text(.appTagline))
    }

    func makeMenu() -> NSMenu {
        let menu = NSMenu(title: model.copy.text(.appName))
        menu.autoenablesItems = false
        menu.minimumWidth = 240
        func item(_ key: FuwaString, _ selector: Selector, enabled: Bool = true, id: UUID? = nil) -> NSMenuItem {
            let item = NSMenuItem(title: model.copy.text(key), action: selector, keyEquivalent: "")
            item.target = self
            item.isEnabled = enabled
            let symbol: String? = switch key {
            case .pinFrontWindow: "pin"
            case .chooseWindow: "macwindow.badge.plus"
            case .selectRegion: "rectangle.dashed"
            case .hideAllPins: "eye.slash"
            case .showAllPins: "eye"
            case .freeze: "pause"
            case .resume: "play"
            case .replaceSource: "arrow.triangle.2.circlepath"
            case .unpin, .clearAll: "pin.slash"
            case .lockReference: "lock"
            case .unlockReference: "lock.open"
            case .settings: "gearshape"
            case .gettingStarted: "questionmark.circle"
            case .showControls: "slider.horizontal.3"
            case .referenceWindow: "pip.enter"
            case .followOriginal: "pip.exit"
            default: nil
            }
            if let symbol { item.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil) }
            item.representedObject = id
            item.identifier = NSUserInterfaceItemIdentifier(key.rawValue)
            return item
        }
        func heading(_ title: String) -> NSMenuItem {
            let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            item.isEnabled = false
            return item
        }
        func shortened(_ title: String) -> String {
            let attributes: [NSAttributedString.Key: Any] = [.font: NSFont.menuFont(ofSize: 0)]
            if (title as NSString).size(withAttributes: attributes).width <= 320 { return title }
            let characters = Array(title)
            for count in stride(from: min(characters.count - 1, 51), through: 0, by: -1) {
                let value = String(characters.prefix((count + 1) / 2)) + "…" + String(characters.suffix(count / 2))
                if (value as NSString).size(withAttributes: attributes).width <= 320 { return value }
            }
            return "…"
        }
        if let notice = model.notice {
            let row = NSMenuItem(title: shortened(notice.message), action: #selector(openNotice), keyEquivalent: "")
            row.target = self
            row.toolTip = notice.message
            // The visible title is shortened to fit the menu. VoiceOver should
            // hear the full notice, which the tooltip only exposes to pointer users.
            if row.title != notice.message {
                row.setAccessibilityLabel(notice.message)
            }
            if notice.kind == .error {
                row.image = NSImage(systemSymbolName: "exclamationmark.circle", accessibilityDescription: "")
            }
            menu.addItem(row)
            menu.addItem(.separator())
        } else if model.hasPermissionWarning {
            menu.addItem(item(.permissionAttention, #selector(openSettings)))
            menu.addItem(.separator())
        }
        let pin = item(.pinFrontWindow, #selector(pinFrontWindow), enabled: !model.isPinningFrontWindow && !model.isClearingAll)
        // Display the shortcut here; the existing Carbon handler owns it.
        if model.shortcutIsActive { pin.title += "  \(model.shortcut.displayString)" }
        pin.toolTip = model.shortcutIsActive ? model.shortcut.displayString : model.copy.text(.shortcutInactive)
        menu.addItem(pin)
        let choose = item(.chooseWindow, #selector(chooseWindow),
                          enabled: !model.isPinningFrontWindow && !model.isClearingAll && !model.isCapturingRegion)
        choose.title += "…"
        menu.addItem(choose)
        let region = item(.selectRegion, #selector(selectRegion),
                          enabled: !model.isPinningFrontWindow && !model.isClearingAll && !model.isCapturingRegion)
        region.title += "…"
        if model.regionCaptureShortcutIsActive { region.title += "  \(model.regionCaptureShortcut.displayString)" }
        region.toolTip = model.copy.text(.regionShortcutNote)
        menu.addItem(region)
        if !model.pins.isEmpty {
            let visibility = item(model.arePinsHidden ? .showAllPins : .hideAllPins,
                                  #selector(togglePinsVisibility), enabled: !model.isClearingAll)
            // Carbon owns the global shortcut; the native menu only displays it.
            if model.visibilityShortcutIsActive { visibility.title += "  \(model.visibilityShortcut.displayString)" }
            visibility.toolTip = model.copy.text(.visibilityShortcutNote)
            menu.addItem(visibility)
            if model.canArrangeReferences {
                let arrange = NSMenuItem(title: model.copy.text(.arrangeReferences), action: nil, keyEquivalent: "")
                arrange.identifier = NSUserInterfaceItemIdentifier(FuwaString.arrangeReferences.rawValue)
                let corners = NSMenu()
                for corner in ReferenceArrangementCorner.allCases {
                    let option = NSMenuItem(title: model.copy.arrangementTitle(corner), action: #selector(arrangeReferences(_:)), keyEquivalent: "")
                    option.target = self
                    option.representedObject = corner.rawValue
                    corners.addItem(option)
                }
                arrange.submenu = corners
                menu.addItem(arrange)
            }
            if model.canGroupReferences {
                let boards = NSMenuItem(title: model.copy.text(.referenceBoards), action: nil, keyEquivalent: "")
                boards.identifier = NSUserInterfaceItemIdentifier(FuwaString.referenceBoards.rawValue)
                let presets = NSMenu()
                for preset in ReferenceBoardPreset.allCases {
                    let option = NSMenuItem(title: model.copy.boardPresetTitle(preset), action: #selector(applyBoardPreset(_:)), keyEquivalent: "")
                    option.target = self
                    option.representedObject = preset.rawValue
                    if preset == .group {
                        option.keyEquivalent = "g"
                        option.keyEquivalentModifierMask = [.command, .option]
                    }
                    presets.addItem(option)
                }
                presets.addItem(.separator())
                let undo = NSMenuItem(title: model.copy.text(.undoBoardChange), action: #selector(undoBoardChange), keyEquivalent: "z")
                undo.keyEquivalentModifierMask = [.command]
                undo.target = self
                presets.addItem(undo)
                let redo = NSMenuItem(title: model.copy.text(.redoBoardChange), action: #selector(redoBoardChange), keyEquivalent: "z")
                redo.keyEquivalentModifierMask = [.command, .shift]
                redo.target = self
                presets.addItem(redo)
                boards.submenu = presets
                menu.addItem(boards)
            }
        }
        menu.addItem(.separator())
        menu.addItem(heading(model.pins.isEmpty ? model.copy.text(.emptyTitle) : model.copy.pinsCount(model.pins.count)))
        for pin in model.pins {
            let title = "\(pin.applicationName) — \(pin.displayTitle(in: model.pins))"
            let row = NSMenuItem(title: shortened(title), action: nil, keyEquivalent: "")
            row.toolTip = title
            if row.title != title { row.setAccessibilityLabel(title) }
            let symbol = pin.isHidden ? "eye.slash" : pin.options.isLocked ? "lock.fill" :
                pin.canResume ? "pause.fill" : pin.isRegionPin ? "rectangle.dashed" : "macwindow"
            row.image = NSImage(systemSymbolName: symbol, accessibilityDescription: pin.statusTitle(model.copy))
            let submenu = NSMenu()
            submenu.autoenablesItems = false
            submenu.addItem(heading(pin.statusTitle(model.copy)))
            submenu.addItem(item(.showControls, #selector(showControls(_:)),
                                 enabled: pin.canShowControls && !pin.isHidden, id: pin.id))
            let available = !model.busyPinIDs.contains(pin.id) && !model.isClearingAll
            if pin.canFreeze {
                submenu.addItem(item(.freeze, #selector(pause(_:)),
                                     enabled: available && !pin.isAwaitingFreshFrame, id: pin.id))
            }
            if pin.canResume { submenu.addItem(item(.resume, #selector(resume(_:)), enabled: available, id: pin.id)) }
            if pin.canReplaceSource {
                submenu.addItem(item(.replaceSource, #selector(replaceSource(_:)),
                                     enabled: available && !model.isChoosingWindow, id: pin.id))
            }
            submenu.addItem(.separator())
            if !pin.isRegionPin && pin.options.captureRegion == nil {
                submenu.addItem(item(pin.options.presentationMode == .reference ? .followOriginal : .referenceWindow,
                                   #selector(toggleReferenceMode(_:)), enabled: available && pin.canShowControls, id: pin.id))
            }
            if pin.options.presentationMode == .reference {
                let lock = item(pin.options.isLocked ? .unlockReference : .lockReference,
                                #selector(toggleReferenceLock(_:)), enabled: available && pin.canShowControls, id: pin.id)
                lock.toolTip = model.copy.text(.lockReferenceHelp)
                submenu.addItem(lock)
            }
            let onTop = item(.alwaysOnTop, #selector(toggleAlwaysOnTop(_:)), enabled: available, id: pin.id)
            onTop.state = pin.options.alwaysOnTop ? .on : .off
            onTop.toolTip = model.copy.text(.alwaysOnTopHelp)
            submenu.addItem(onTop)
            submenu.addItem(item(.unpin, #selector(unpin(_:)), enabled: available, id: pin.id))
            row.submenu = submenu
            menu.addItem(row)
        }
        if !model.pins.isEmpty {
            menu.addItem(item(.clearAll, #selector(clearAll), enabled: !model.isClearingAll))
        }
        menu.addItem(.separator())
        menu.addItem(item(.openFuwa, #selector(openFuwa)))
        let settings = item(.settings, #selector(openSettings))
        settings.title += "…"
        settings.keyEquivalent = ","
        settings.keyEquivalentModifierMask = .command
        menu.addItem(settings)
        menu.addItem(item(.about, #selector(about)))
        menu.addItem(item(.gettingStarted, #selector(openGuide)))
        menu.addItem(.separator())
        let quit = item(.quit, #selector(quit))
        quit.keyEquivalent = "q"
        quit.keyEquivalentModifierMask = .command
        menu.addItem(quit)
        return menu
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let contents = makeMenu()
        for item in Array(contents.items) { contents.removeItem(item); menu.addItem(item) }
    }
    func menuWillOpen(_ menu: NSMenu) { menuSession = UUID(); onWillShowMenu() }
    func menuDidClose(_ menu: NSMenu) {
        let session = menuSession
        // AppKit can close a menu before sending its selected action. Allow the
        // action to claim the prepared window before discarding the snapshot.
        DispatchQueue.main.async { [weak self] in
            guard let self, let session, menuSession == session else { return }
            menuSession = nil
            onDidCloseMenu()
        }
    }
    @objc private func pinFrontWindow() { model.pinFrontWindow() }
    @objc private func chooseWindow() { model.chooseWindow() }
    @objc private func selectRegion() { model.beginRegionCapture() }
    @objc private func openFuwa() { model.showPins(); model.openMainWindow() }
    @objc private func openSettings() { model.showSettings(); model.openMainWindow() }
    @objc private func openNotice() { model.openMainWindow() }
    @objc private func about() { model.showAbout() }
    @objc private func openGuide() { model.showGuide(); model.openMainWindow() }
    @objc private func arrangeReferences(_ sender: NSMenuItem) {
        guard let value = sender.representedObject as? String, let corner = ReferenceArrangementCorner(rawValue: value) else { return }
        model.arrangeReferences(in: corner)
    }
    @objc private func applyBoardPreset(_ sender: NSMenuItem) {
        guard let value = sender.representedObject as? String, let preset = ReferenceBoardPreset(rawValue: value) else { return }
        model.applyBoardPreset(preset)
    }
    @objc private func undoBoardChange() { model.undoBoardChange() }
    @objc private func redoBoardChange() { model.redoBoardChange() }
    @objc private func clearAll() { model.clearAll() }
    @objc private func togglePinsVisibility() { model.togglePinsVisibility() }
    @objc private func quit() { model.quit() }
    @objc private func showControls(_ sender: NSMenuItem) { if let id = sender.representedObject as? UUID { model.showControls(id) } }
    @objc private func pause(_ sender: NSMenuItem) { if let id = sender.representedObject as? UUID { model.freeze(id) } }
    @objc private func replaceSource(_ sender: NSMenuItem) {
        if let id = sender.representedObject as? UUID { model.chooseReplacement(for: id) }
    }
    @objc private func resume(_ sender: NSMenuItem) { if let id = sender.representedObject as? UUID { model.resume(id) } }
    @objc private func unpin(_ sender: NSMenuItem) { if let id = sender.representedObject as? UUID { model.unpin(id) } }
    @objc private func toggleReferenceMode(_ sender: NSMenuItem) {
        if let id = sender.representedObject as? UUID { model.toggleReferenceMode(id) }
    }

    @objc private func toggleReferenceLock(_ sender: NSMenuItem) {
        if let id = sender.representedObject as? UUID { model.toggleReferenceLock(id) }
    }

    @objc private func toggleAlwaysOnTop(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? UUID,
              let pin = model.pins.first(where: { $0.id == id }) else { return }
        var options = pin.options
        options.alwaysOnTop.toggle()
        model.setPinOptions(options, for: id)
    }
}
