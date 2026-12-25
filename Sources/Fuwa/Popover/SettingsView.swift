import FuwaCore
import SwiftUI

@MainActor
struct SettingsView: View {
    @ObservedObject var model: AppModel
    @State private var permissionFirst: Bool

    init(model: AppModel) {
        self.model = model
        // Keep the recovery button in view, and the layout steady on return.
        _permissionFirst = State(initialValue: model.screenRecordingPermission == .denied)
    }

    private var copy: FuwaCopy { model.copy }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if permissionFirst { permissionGroup }
                settingsGroup(copy.text(.general), symbol: "globe") {
                    languageControls
                        .padding(.vertical, 8)
                }

                settingsGroup(copy.text(.keyboardShortcuts), symbol: "keyboard") {
                    shortcut(.pin, title: .pinShortcutAction, help: .shortcutNote,
                             active: model.shortcutIsActive)
                        .padding(.vertical, 8)
                    rowDivider
                    shortcut(.visibility, title: .visibilityShortcutAction, help: .visibilityShortcutNote,
                             active: model.visibilityShortcutIsActive)
                        .padding(.vertical, 8)
                    rowDivider
                    shortcut(.regionCapture, title: .selectRegion, help: .regionShortcutNote,
                             active: model.regionCaptureShortcutIsActive)
                        .padding(.vertical, 8)
                    rowDivider
                    holdToHideControls
                        .padding(.vertical, 8)
                }

                settingsGroup(copy.text(.startupAndDock), symbol: "dock.rectangle") {
                    launchAtLoginControls
                        .padding(.vertical, 8)
                    rowDivider
                    keepInDockControls
                        .padding(.vertical, 8)
                }

                if !permissionFirst { permissionGroup }

                settingsGroup(copy.text(.softwareUpdate), symbol: "arrow.down.circle") {
                    softwareUpdateControls
                        .padding(.vertical, 8)
                }

                rowDivider

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) {
                        appName
                        Spacer(minLength: 8)
                        aboutButton
                        quitButton
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        appName

                        HStack(spacing: 12) {
                            Spacer()
                            aboutButton
                            quitButton
                        }
                    }
                }
                .padding(.bottom, 4)
            }
            .padding(.horizontal, 24)
            .padding(.top, 18)
            .padding(.bottom, 20)
        }
        .tint(FuwaAppearance.lavender)
        .scrollIndicators(.automatic)
        .fuwaDropdowns()
    }

    private var permissionGroup: some View {
        settingsGroup(copy.text(.permissions), symbol: "lock.shield") {
            PermissionSettingsRow(
                title: copy.text(.screenRecording),
                note: copy.text(.screenRecordingNote),
                state: model.screenRecordingPermission,
                copy: copy,
                openSettings: model.requestScreenRecordingPermission
            )
        }
    }

    private func shortcut(_ purpose: ShortcutRecordingPurpose, title: FuwaString, help: FuwaString,
                          active: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(copy.text(title))
                    .font(FuwaTypography.settingTitle)
                    .fixedSize(horizontal: false, vertical: true)
                FuwaHelpIcon(title: copy.text(title), text: copy.text(help))
                Spacer(minLength: 4)
                // Keep a single recorder mounted when a longer prompt replaces
                // the shortcut, so keyboard focus survives the layout change.
                ShortcutRecorder(model: model, purpose: purpose)
                    .frame(maxWidth: 170, alignment: .trailing)
                    .fixedSize(horizontal: true, vertical: true)
                    .layoutPriority(1)
            }
            if !active {
                Label(copy.text(purpose == .visibility ? .visibilityShortcutInactive : .shortcutInactive),
                      systemImage: "exclamationmark.circle")
                    .font(.caption)
                    .foregroundStyle(FuwaAppearance.warning)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
            }
        }
    }

    private var keepInDockControls: some View {
        HStack(spacing: 12) {
            HStack(spacing: 4) {
                Text(copy.text(.keepInDock))
                    .font(FuwaTypography.settingTitle)
                    .fixedSize(horizontal: false, vertical: true)
                FuwaHelpIcon(title: copy.text(.keepInDock), text: copy.text(.keepInDockNote))
            }
            Spacer(minLength: 8)
            Toggle(copy.text(.keepInDock), isOn: Binding(
                get: { model.keepInDock },
                set: { model.setKeepInDock($0) }
            ))
            .labelsHidden()
            .toggleStyle(.switch)
            .controlSize(.small)
            .help(copy.text(.keepInDockNote))
            .accessibilityHint(copy.text(.keepInDockNote))
        }
    }

    private var holdToHideControls: some View {
        HStack(spacing: 12) {
            HStack(spacing: 4) {
                Text(copy.text(.holdToHide))
                    .font(FuwaTypography.settingTitle)
                    .fixedSize(horizontal: false, vertical: true)
                FuwaHelpIcon(title: copy.text(.holdToHide), text: copy.text(.holdToHideNote))
            }
            Spacer(minLength: 8)
            Toggle(copy.text(.holdToHide), isOn: Binding(
                get: { model.holdToHideEnabled },
                set: { model.setHoldToHideEnabled($0) }
            ))
            .labelsHidden()
            .toggleStyle(.switch)
            .controlSize(.small)
            .help(copy.text(.holdToHideNote))
            .accessibilityHint(copy.text(.holdToHideNote))
        }
    }

    private var languageControls: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 16) {
                Text(copy.text(.language)).font(FuwaTypography.settingTitle)
                Spacer(minLength: 12)
                languageChoices.fixedSize()
            }
            VStack(alignment: .leading, spacing: 8) {
                Text(copy.text(.language)).font(FuwaTypography.settingTitle)
                languageChoices
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }

    private var languageChoices: some View {
        FuwaDropdown(title: copy.text(.language), options: FuwaLanguagePreference.allCases,
            selection: Binding(get: { model.languagePreference }, set: { model.setLanguage($0) }),
            optionLabel: { $0 == .system ? copy.text(.systemLanguage) : $0.resolved.nativeName })
    }

    private var appName: some View {
        Text(copy.text(.appName))
            .font(FuwaTypography.settingTitle)
    }

    @ViewBuilder
    private var softwareUpdateControls: some View {
        let state = model.softwareUpdate
        VStack(alignment: .leading, spacing: 9) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) {
                    updateStatus(state)
                    Spacer(minLength: 8)
                    updateActions(state)
                }
                VStack(alignment: .leading, spacing: 10) {
                    updateStatus(state)
                    updateActions(state)
                }
            }

            if let notes = state.releaseNotes,
               state.phase == .available || state.phase == .ready {
                VStack(alignment: .leading, spacing: 4) {
                    Text(copy.text(.releaseNotes))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    ScrollView {
                        Text(notes)
                            .font(.caption)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    }
                    .frame(maxHeight: 112)
                }
            }

            updateProgress(state)
        }
        .accessibilityElement(children: .contain)
    }

    private func updateStatus(_ state: SoftwareUpdateState) -> some View {
        Text(updateStatusText(state))
            .font(FuwaTypography.settingTitle)
            .foregroundStyle(updateStatusColor(state))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(updateStatusText(state))
    }

    private func updateStatusColor(_ state: SoftwareUpdateState) -> Color {
        switch state.phase {
        case .current, .ready: FuwaAppearance.success
        case .failed: FuwaAppearance.error
        default: FuwaAppearance.ink
        }
    }

    private func updateActions(_ state: SoftwareUpdateState) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                updatePrimaryAction(state)
                updateSecondaryActions(state)
            }
            VStack(alignment: .leading, spacing: 8) {
                updatePrimaryAction(state)
                updateSecondaryActions(state)
            }
        }
    }

    @ViewBuilder
    private func updateProgress(_ state: SoftwareUpdateState) -> some View {
        switch state.phase {
        case .checking, .installing:
            ProgressView()
                .controlSize(.small)
                .accessibilityLabel(updateStatusText(state))
        case .downloading:
            if let progress = state.downloadProgress {
                ProgressView(value: progress)
                    .accessibilityValue(Text(progress.formatted(.percent.precision(.fractionLength(0)))))
            } else {
                ProgressView()
                    .controlSize(.small)
                    .accessibilityLabel(copy.text(.downloadingUpdate))
            }
        case .extracting:
            if let progress = state.normalizedExtractionProgress {
                ProgressView(value: progress)
                    .accessibilityValue(Text(progress.formatted(.percent.precision(.fractionLength(0)))))
            } else {
                ProgressView()
                    .controlSize(.small)
                    .accessibilityLabel(copy.text(.extractingUpdate))
            }
        case .idle, .current, .available, .ready, .cancelled, .failed:
            EmptyView()
        }
    }

    @ViewBuilder
    private func updatePrimaryAction(_ state: SoftwareUpdateState) -> some View {
        switch state.phase {
        case .idle, .current:
            Button(copy.text(.checkForUpdates), action: model.checkForUpdates)
                .buttonStyle(FuwaQuietButtonStyle())
        case .available:
            Button(copy.text(.downloadUpdate), action: model.downloadUpdate)
                .buttonStyle(FuwaQuietButtonStyle())
        case .ready:
            Button(copy.text(.restartAndUpdate), action: model.installAndRelaunchUpdate)
                .buttonStyle(FuwaQuietButtonStyle())
                .keyboardShortcut(.defaultAction)
        case .cancelled, .failed:
            Button(copy.text(.retryUpdate), action: model.checkForUpdates)
                .buttonStyle(FuwaQuietButtonStyle())
        case .checking, .downloading, .extracting, .installing:
            EmptyView()
        }
    }

    @ViewBuilder
    private func updateSecondaryActions(_ state: SoftwareUpdateState) -> some View {
        if state.canCancel || state.phase == .available {
            Button(copy.text(.cancel), action: model.cancelUpdate)
                .buttonStyle(FuwaPlainButtonStyle())
        }
        if state.phase == .failed {
            Button(action: model.openLatestRelease) {
                Label(copy.text(.openReleasePage), systemImage: "arrow.up.right")
            }
            .buttonStyle(FuwaPlainButtonStyle())
            .fuwaLinkCursor()
            .help(copy.text(.releaseRecoveryHint))
            .accessibilityHint(copy.text(.releaseRecoveryHint))
        }
    }

    private func updateStatusText(_ state: SoftwareUpdateState) -> String {
        switch state.phase {
        case .idle:
            return "\(copy.text(.version)) \(state.currentVersion)"
        case .checking:
            return copy.text(.checkingForUpdates)
        case .current:
            return "\(copy.text(.upToDate)) \(copy.text(.version)) \(state.currentVersion)."
        case .available:
            return [copy.text(.updateAvailable), state.availableVersion]
                .compactMap { $0 }
                .joined(separator: " ")
        case .downloading:
            if let progress = state.downloadProgress {
                return "\(copy.text(.downloadingUpdate)) \(progress.formatted(.percent.precision(.fractionLength(0))))"
            }
            return copy.text(.downloadingUpdate)
        case .extracting:
            return copy.text(.extractingUpdate)
        case .ready:
            return copy.text(.readyToInstall)
        case .installing:
            return copy.text(.installingUpdate)
        case .cancelled:
            return copy.text(.updateCancelled)
        case .failed:
            return state.errorMessage ?? copy.text(.updateFailedMessage)
        }
    }

    private var aboutButton: some View {
        Button(copy.text(.about), action: model.showAbout)
            .buttonStyle(FuwaPlainButtonStyle())
    }

    private var quitButton: some View {
        Button(copy.text(.quit), action: model.quit)
            .buttonStyle(FuwaPlainButtonStyle())
            .keyboardShortcut("q", modifiers: .command)
    }

    private var launchAtLoginControls: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 12) {
                Text(copy.text(.launchAtLogin))
                    .font(FuwaTypography.settingTitle)
                Spacer(minLength: 8)
                launchAtLoginToggle
            }

            if model.launchAtLoginState == .requiresApproval {
                Text(copy.text(.launchAtLoginApproval))
                    .font(.caption)
                    .foregroundStyle(FuwaAppearance.warning)
                    .fixedSize(horizontal: false, vertical: true)
                HStack {
                    Spacer()
                    openLoginItemsButton
                }
            } else if model.shouldOfferLoginItemsSettings {
                HStack {
                    Spacer()
                    openLoginItemsButton
                }
            }
        }
    }

    private var launchAtLoginToggle: some View {
        Toggle(
            copy.text(.launchAtLogin),
            isOn: Binding(
                get: { model.launchAtLogin },
                set: { model.setLaunchAtLogin($0) }
            )
        )
        .labelsHidden()
        .toggleStyle(.switch)
        .font(FuwaTypography.settingTitle)
        .controlSize(.small)
        .disabled(model.isUpdatingLaunchAtLogin)
    }

    private var openLoginItemsButton: some View {
        Button(copy.text(.openLoginItems), action: model.openLoginItemsSettings)
            .buttonStyle(FuwaQuietButtonStyle())
            .help(copy.text(.openLoginItems))
            .accessibilityHint(copy.text(.launchAtLoginApproval))
    }

    private func settingsGroup<Content: View>(
        _ title: String,
        symbol: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 7) {
                Image(systemName: symbol)
                    .frame(width: 16)
                    .accessibilityHidden(true)
                Text(title)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            .font(.callout.weight(.semibold))
            .foregroundStyle(FuwaAppearance.lavender)
            VStack(alignment: .leading, spacing: 0, content: content)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(FuwaAppearance.border)
            .frame(height: 1)
            .opacity(0.5)
            .accessibilityHidden(true)
    }
}

private struct PermissionSettingsRow: View {
    let title: String
    let note: String
    let state: FuwaPermissionState
    let copy: FuwaCopy
    let openSettings: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 16) {
                permissionDescription
                Spacer(minLength: 12)
                permissionControls
            }

            VStack(alignment: .leading, spacing: 9) {
                permissionDescription
                permissionControls
            }
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .contain)
    }

    private var permissionDescription: some View {
        HStack(spacing: 6) {
            Text(title).font(FuwaTypography.settingTitle)
            FuwaHelpIcon(title: title, text: note)
        }
    }

    private var permissionControls: some View {
        VStack(alignment: .trailing, spacing: 6) {
            Label(copy.text(state == .granted ? .ready : state == .unknown ? .permissionUnknown : .permissionNotEnabled),
                  systemImage: state == .granted ? "checkmark.circle" : "minus.circle")
                .font(.caption)
                .foregroundStyle(state == .granted ? FuwaAppearance.success : FuwaAppearance.warning)
            if state != .granted {
                openSettingsButton
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var openSettingsButton: some View {
        let label = copy.text(state == .unknown ? .allowScreenRecording : .openSettings)
        return Button(label, action: openSettings)
            .buttonStyle(FuwaQuietButtonStyle())
            .help(label)
            .accessibilityHint(note)
    }
}
