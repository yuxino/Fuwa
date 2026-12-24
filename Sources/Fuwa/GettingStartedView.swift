import SwiftUI

/// A task-oriented first run page, also available from the title bar at any time.
@MainActor
struct GettingStartedView: View {
    @ObservedObject var model: AppModel
    private var copy: FuwaCopy { model.copy }
    private var permissionReady: Bool { model.screenRecordingPermission == .granted }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 14) {
                        FuwaPortrait(size: 84)
                        VStack(alignment: .leading, spacing: 7) {
                            Text(copy.text(.guideTitle))
                                .font(.system(size: 20, weight: .semibold))
                            Text(copy.text(.guideIntroduction))
                                .font(.body).foregroundStyle(FuwaAppearance.secondaryText)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }

                    VStack(spacing: 14) {
                        step(1, title: .guidePermissionTitle, body: .guidePermissionBody) {
                            if permissionReady {
                                Label(copy.text(.ready), systemImage: "checkmark")
                                    .font(.callout.weight(.medium))
                                    .foregroundStyle(FuwaAppearance.success)
                            } else {
                                Button(copy.text(model.screenRecordingPermission == .unknown ? .allowScreenRecording : .openSettings),
                                       action: model.requestScreenRecordingPermission)
                                    .buttonStyle(FuwaPrimaryButtonStyle(expands: false, compact: true))
                            }
                        }
                        step(2, title: .guideChooseTitle, body: .guideChooseBody) {
                            if model.shortcutIsActive {
                                FuwaKeyCaps(shortcut: model.shortcut)
                                    .help(copy.text(.shortcutNote))
                            }
                        }
                        step(3, title: .selectRegion, body: .regionOverlayInstructions) {
                            if model.regionCaptureShortcutIsActive {
                                FuwaKeyCaps(shortcut: model.regionCaptureShortcut)
                                    .help(copy.text(.regionShortcutNote))
                            }
                        }
                        step(4, title: .guideReferenceTitle, body: .guideReferenceBody) {
                            EmptyView()
                        }
                    }

                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollIndicators(.automatic)
            .scrollIndicatorsFlash(onAppear: true)
            Divider()
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) { chooseButton; laterButton; Spacer(minLength: 0) }
                VStack(alignment: .leading, spacing: 12) { chooseButton; laterButton }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 24).padding(.vertical, 12)
        }
    }

    private var chooseButton: some View {
        Button(action: model.chooseWindow) {
            Label(copy.text(.chooseWindow), systemImage: "plus")
        }
        .buttonStyle(FuwaPrimaryButtonStyle(expands: false))
        .disabled(!permissionReady || model.isPinningFrontWindow || model.isClearingAll)
    }

    private var laterButton: some View {
        Button(copy.text(permissionReady ? .guideDone : .guideLater), action: model.showPins)
            .buttonStyle(FuwaPlainButtonStyle())
            .help(copy.text(.guideReturnHint))
    }

    private func step<Accessory: View>(_ number: Int, title: FuwaString, body: FuwaString,
                                      @ViewBuilder accessory: () -> Accessory) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(String(number)).font(.system(.caption, design: .monospaced).weight(.medium))
                .foregroundStyle(FuwaAppearance.lavender)
                .frame(width: 24, height: 24)
                .background(FuwaAppearance.wash, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(copy.text(title)).font(.body.weight(.semibold))
                Text(copy.text(body)).font(.body).foregroundStyle(FuwaAppearance.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                accessory()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
