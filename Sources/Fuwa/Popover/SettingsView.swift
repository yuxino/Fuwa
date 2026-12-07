import FuwaCore
import SwiftUI

@MainActor
struct SettingsView: View {
    @ObservedObject var model: AppModel

    private var copy: FuwaCopy { model.copy }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                settingsGroup(copy.text(.general)) {
                    languageControls
                        .padding(.vertical, 10)
                }

                settingsGroup(copy.text(.keyboardShortcuts)) {
                    pinShortcutControls
                        .padding(.vertical, 10)
                    rowDivider
                    visibilityShortcutControls
                        .padding(.vertical, 10)
                    rowDivider
                    regionShortcutControls
                        .padding(.vertical, 10)
                    rowDivider
                    holdToHideControls
                        .padding(.vertical, 10)
                }

                settingsGroup(copy.text(.startupAndDock)) {
                    launchAtLoginControls
                        .padding(.vertical, 10)
                    rowDivider
                    keepInDockControls
                        .padding(.vertical, 10)
                }

                settingsGroup(copy.text(.permissions)) {
                    PermissionSettingsRow(
                        title: copy.text(.screenRecording),
                        note: copy.text(.screenRecordingNote),
                        state: model.screenRecordingPermission,
                        copy: copy,
                        openSettings: model.openScreenRecordingSettings
                    )
                }

                settingsGroup(copy.text(.softwareUpdate)) {
                    softwareUpdateControls
                        .padding(.vertical, 10)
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
        .scrollIndicators(.automatic)
        .fuwaDropdowns()
    }

    private var pinShortcutControls: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                shortcutDescription
                Spacer(minLength: 10)
                ShortcutRecorder(model: model)
                    .frame(maxWidth: 170, alignment: .trailing)
            }
            VStack(alignment: .leading, spacing: 10) {
                shortcutDescription
                ShortcutRecorder(model: model)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var visibilityShortcutControls: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                visibilityShortcutDescription
                Spacer(minLength: 10)
                ShortcutRecorder(model: model, purpose: .visibility)
                    .frame(maxWidth: 170, alignment: .trailing)
            }
            VStack(alignment: .leading, spacing: 10) {
                visibilityShortcutDescription
                ShortcutRecorder(model: model, purpose: .visibility)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var regionShortcutControls: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                regionShortcutDescription
                Spacer(minLength: 10)
                ShortcutRecorder(model: model, purpose: .regionCapture)
                    .frame(maxWidth: 170, alignment: .trailing)
            }
            VStack(alignment: .leading, spacing: 10) {
                regionShortcutDescription
                ShortcutRecorder(model: model, purpose: .regionCapture)
                    .frame(maxWidth: .infinity, alignment: .leading)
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

    private var shortcutDescription: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Text(copy.text(.pinShortcut)).font(FuwaTypography.settingTitle)
                FuwaHelpIcon(title: copy.text(.pinShortcut), text: copy.text(.shortcutNote))
            }

            if !model.shortcutIsActive {
                Label(copy.text(.shortcutInactive), systemImage: "exclamationmark.circle")
                    .font(.caption)
                    .foregroundStyle(FuwaAppearance.warning)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
            }
        }
    }

    private var visibilityShortcutDescription: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Text(copy.text(.visibilityShortcut)).font(FuwaTypography.settingTitle)
                FuwaHelpIcon(title: copy.text(.visibilityShortcut), text: copy.text(.visibilityShortcutNote))
            }
            if !model.visibilityShortcutIsActive {
                Label(copy.text(.visibilityShortcutInactive), systemImage: "exclamationmark.circle")
                    .font(.caption).foregroundStyle(FuwaAppearance.warning)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
            }
        }
    }

    private var regionShortcutDescription: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Text(copy.text(.regionShortcut)).font(FuwaTypography.settingTitle)
                FuwaHelpIcon(title: copy.text(.regionShortcut), text: copy.text(.regionShortcutNote))
            }
            if !model.regionCaptureShortcutIsActive {
                Label(copy.text(.shortcutInactive), systemImage: "exclamationmark.circle")
                    .font(.caption).foregroundStyle(FuwaAppearance.warning)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
            }
        }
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
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 10) {
                Text(title)
                    .font(FuwaTypography.sectionTitle)
                    .foregroundStyle(FuwaAppearance.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                rowDivider
            }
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
        .padding(.vertical, 12)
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
            Label(copy.text(state == .granted ? .ready : .permissionNotEnabled),
                  systemImage: state == .granted ? "checkmark.circle" : "minus.circle")
                .font(.caption)
                .foregroundStyle(state == .granted ? FuwaAppearance.success : FuwaAppearance.warning)
            if state != .granted {
                openSettingsButton
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private var openSettingsButton: some View {
        Button(copy.text(.openSettings), action: openSettings)
            .buttonStyle(FuwaQuietButtonStyle())
            .help(copy.text(.openSettings))
            .accessibilityHint(note)
    }
}
