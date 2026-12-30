import SwiftUI
import FuwaCore

@MainActor
struct PinsView: View {
    @ObservedObject var model: AppModel
    private var copy: FuwaCopy { model.copy }
    private var actionsUnavailable: Bool {
        model.isPinningFrontWindow || model.isClearingAll || model.isCapturingRegion
    }

    var body: some View {
        if model.pins.isEmpty {
            pinLauncher
        } else {
            HStack(spacing: 8) {
                Button(action: model.chooseWindow) {
                    Label(copy.text(.chooseWindow), systemImage: "macwindow.badge.plus")
                        .lineLimit(2)
                }
                .buttonStyle(FuwaPrimaryButtonStyle(expands: false, compact: true))
                .keyboardShortcut("o", modifiers: .command)
                .disabled(actionsUnavailable)
                .help("\(copy.text(.chooseWindow))  ⌘O")
                Button(action: model.beginRegionCapture) {
                    Label(copy.text(.selectRegion), systemImage: "rectangle.dashed")
                        .lineLimit(2)
                }
                .buttonStyle(FuwaQuietButtonStyle())
                .disabled(actionsUnavailable)
                .help(copy.text(.regionShortcutNote))
                Spacer(minLength: 0)
                if model.canArrangeReferences {
                    Menu {
                        ForEach(ReferenceArrangementCorner.allCases, id: \.self) { corner in
                            Button(copy.arrangementTitle(corner)) { model.arrangeReferences(in: corner) }
                        }
                        if model.canGroupReferences {
                            Divider()
                            ForEach(ReferenceBoardPreset.allCases, id: \.self) { preset in
                                Button(copy.boardPresetTitle(preset)) { model.applyBoardPreset(preset) }
                            }
                            Divider()
                            Button(copy.text(.undoBoardChange)) { model.undoBoardChange() }
                            Button(copy.text(.redoBoardChange)) { model.redoBoardChange() }
                        }
                    } label: {
                        Image(systemName: "rectangle.3.group").font(.body.weight(.medium))
                            .frame(width: 24, height: 26)
                    }
                    .menuStyle(.borderlessButton).fixedSize()
                    .accessibilityLabel(copy.text(.arrangeReferences)).help(copy.text(.arrangeReferences))
                }
                Menu {
                    Button(role: .destructive, action: model.clearAll) {
                        Label(copy.text(.clearAll), systemImage: "pin.slash")
                    }.disabled(model.isClearingAll)
                } label: {
                    Image(systemName: "ellipsis.circle").font(.title3)
                        .frame(width: 28, height: 28)
                }
                .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
                .accessibilityLabel(copy.text(.moreActions)).help(copy.text(.moreActions))
            }
            .padding(.horizontal, 18).padding(.bottom, 10).padding(.top, 5)
            Divider()
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(model.pins.enumerated()), id: \.element.id) { index, pin in
                        PinRowView(model: model, pin: pin).padding(.horizontal, 18)
                        if index < model.pins.count - 1 {
                            Divider().opacity(0.6).padding(.leading, 68)
                        }
                    }
                }
            }
            .scrollIndicators(.automatic)
            Divider()
            HStack(spacing: 8) {
                Button(action: model.togglePinsVisibility) {
                    HStack(spacing: 9) {
                        Label(copy.text(model.arePinsHidden ? .showAllPins : .hideAllPins),
                              systemImage: model.arePinsHidden ? "eye" : "eye.slash")
                        if model.visibilityShortcutIsActive { Text(model.visibilityShortcut.displayString) }
                    }
                }
                .buttonStyle(FuwaPlainButtonStyle())
                .disabled(model.isClearingAll || model.isTogglingVisibility)
                .help(copy.text(.visibilityShortcutNote))
                Spacer()
                Text("\(model.pins.count) / 8").monospacedDigit()
            }
            .font(.callout)
            .foregroundStyle(model.arePinsHidden ? FuwaAppearance.lavender : FuwaAppearance.secondaryText)
            .padding(.horizontal, 20).frame(height: 34)
            .background(FuwaAppearance.sidebar)
        }
    }

    @ViewBuilder private var pinLauncher: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(copy.text(.guideTitle))
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        if model.screenRecordingPermission == .granted {
                            Text(copy.text(.appTagline))
                                .font(.body).foregroundStyle(FuwaAppearance.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        } else {
                            Button(action: model.requestScreenRecordingPermission) {
                                Label(copy.text(model.screenRecordingPermission == .denied ? .openSettings : .allowScreenRecording),
                                      systemImage: "lock")
                            }
                            .buttonStyle(FuwaQuietButtonStyle()).help(copy.text(.screenRecordingNote))
                        }
                    }
                    Spacer(minLength: 0)
                    FuwaPortrait(size: 98)
                }
                .padding(.horizontal, 12).padding(.bottom, 8)
                launch(.chooseWindow, example: .windowExample, symbol: "macwindow.badge.plus",
                       keys: "⌘O", action: model.chooseWindow)
                    .keyboardShortcut("o", modifiers: .command)
                Divider().padding(.leading, 56)
                launch(.selectRegion, example: .regionExample, symbol: "rectangle.dashed",
                       keys: model.regionCaptureShortcutIsActive ? model.regionCaptureShortcut.displayString : "",
                       action: model.beginRegionCapture)
            }
            .padding(.horizontal, 18).padding(.bottom, 10)
            .frame(maxWidth: 600).frame(maxWidth: .infinity)
        }
        Divider()
        HStack(spacing: 10) {
            if model.shortcutIsActive {
                Text(copy.text(.frontShortcutHint)).foregroundStyle(FuwaAppearance.secondaryText)
                FuwaKeyCaps(shortcut: model.shortcut)
            } else {
                Button(copy.text(.shortcutInactive), action: model.showSettings)
                    .buttonStyle(FuwaPlainButtonStyle())
            }
        }
        .font(.callout)
        .frame(maxWidth: .infinity, minHeight: 46)
        .background(FuwaAppearance.sidebar)
        .help(copy.text(.shortcutNote))
    }

    private func launch(_ name: FuwaString, example: FuwaString, symbol: String,
                        keys: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.system(size: 21, weight: .medium))
                    .frame(width: 30, height: 32)
                    .foregroundStyle(FuwaAppearance.lavender)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(copy.text(name)).font(.system(size: 14, weight: .semibold))
                    Text(copy.text(example)).font(.callout)
                        .foregroundStyle(FuwaAppearance.secondaryText)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Text(keys).font(.body.weight(.medium)).foregroundStyle(FuwaAppearance.secondaryText)
                Image(systemName: "chevron.right").font(.caption.weight(.semibold))
                    .foregroundStyle(FuwaAppearance.secondaryText).accessibilityHidden(true)
            }
            .padding(.horizontal, 12).frame(minHeight: 62)
            .contentShape(Rectangle())
        }
        .buttonStyle(FuwaRowButtonStyle())
        .disabled(actionsUnavailable)
        .accessibilityLabel(copy.text(name))
        .accessibilityHint(copy.text(example))
    }
}

struct FuwaKeyCaps: View {
    let shortcut: FuwaCore.KeyboardShortcut

    var body: some View {
        let label = shortcut.keyLabel.trimmingCharacters(in: .whitespacesAndNewlines)
        let keys = shortcut.displayString.dropLast(label.count).map(String.init) + [label]
        HStack(spacing: 4) {
            ForEach(Array(keys.enumerated()), id: \.offset) { _, key in
                Text(key)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .padding(.horizontal, 4)
                    .frame(minWidth: 26, minHeight: 24)
                    .background(FuwaAppearance.sidebar, in: RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(FuwaAppearance.border))
            }
        }
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(shortcut.displayString)
    }
}
