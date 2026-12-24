import FuwaCore
import SwiftUI

/// Compact capsule revealed at the top edge of a reference picture on hover.
/// Every action routes through AppModel so the menu, list, and full controls
/// panel stay in sync with the same option setters.
@MainActor
struct PinHoverToolbarView: View {
    @ObservedObject var model: AppModel
    let pinID: UUID
    @State private var showOpacityPopover = false
    @State private var showRadiusPopover = false

    private var copy: FuwaCopy { model.copy }
    private var busy: Bool { model.busyPinIDs.contains(pinID) || model.isClearingAll }

    var body: some View {
        if let pin = model.pins.first(where: { $0.id == pinID }) {
            ViewThatFits(in: .horizontal) {
                capsule(pin, size: .full)
                capsule(pin, size: .compact)
                capsule(pin, size: .minimal)
            }
            .background {
                Capsule()
                    .fill(FuwaAppearance.canvas)
                    .shadow(color: Color.black.opacity(0.20), radius: 4, y: 1)
            }
            .overlay(Capsule().strokeBorder(FuwaAppearance.border).allowsHitTesting(false))
            .accessibilityElement(children: .contain)
        }
    }

    private enum ToolbarSize { case full, compact, minimal }

    private func capsule(_ pin: PinSnapshot, size: ToolbarSize) -> some View {
        HStack(spacing: size == .minimal ? 0 : 2) {
            playbackButton(pin)
            if size == .full {
                frameRateMenu(pin)
                opacityButton(pin)
                radiusButton(pin)
            }
            if size != .minimal {
                let allSpaces = pin.options.spaceScope == .allSpaces
                toolButton(
                    allSpaces ? "rectangle.on.rectangle" : "rectangle",
                    help: copy.text(.spaceScopeHelp),
                    active: allSpaces,
                    disabled: busy
                ) {
                    change(pin) { $0.spaceScope = allSpaces ? .currentSpace : .allSpaces }
                }
                .accessibilityLabel(copy.text(.showInSpaces))
                .accessibilityValue(copy.text(allSpaces ? .allSpaces : .currentSpace))
                toolButton(
                    pin.options.alwaysOnTop ? "pin.fill" : "pin",
                    help: copy.text(.alwaysOnTopHelp),
                    active: pin.options.alwaysOnTop,
                    disabled: busy
                ) {
                    change(pin) { $0.alwaysOnTop.toggle() }
                }
                .accessibilityLabel(copy.text(.alwaysOnTop))
                .accessibilityValue(copy.text(pin.options.alwaysOnTop ? .optionOn : .optionOff))
            }
            toolButton("ellipsis", help: copy.text(.showControls), disabled: busy) {
                model.showControls(pin.id)
            }
            .accessibilityLabel(copy.text(.showControls))
            if size != .minimal {
                Divider().frame(height: 14).padding(.horizontal, 2)
            }
            toolButton("xmark", help: "\(copy.text(.unpin)) · \(copy.text(.removeExplanation))", disabled: busy) {
                model.unpin(pin.id)
            }
            .accessibilityLabel(copy.text(.unpin))
            .accessibilityHint(copy.text(.removeExplanation))
        }
        .fixedSize(horizontal: true, vertical: false)
        .padding(.horizontal, size == .minimal ? 4 : 6)
        .padding(.vertical, 4)
    }

    private func playbackButton(_ pin: PinSnapshot) -> some View {
        let canPlay = pin.canFreeze || pin.canResume
        return toolButton(
            pin.canFreeze ? "pause.fill" : "play.fill",
            help: canPlay ? copy.text(pin.canFreeze ? .freezeNote : .resumeNote) : pin.stateTitle(copy),
            active: pin.canResume,
            disabled: busy || !canPlay || pin.isAwaitingFreshFrame
        ) {
            if pin.canFreeze { model.freeze(pin.id) } else { model.resume(pin.id) }
        }
        .accessibilityLabel(canPlay ? copy.text(pin.canFreeze ? .freeze : .resume) : pin.stateTitle(copy))
        .accessibilityValue(pin.stateTitle(copy))
    }

    private func frameRateMenu(_ pin: PinSnapshot) -> some View {
        Menu {
            ForEach(PinFrameRate.allCases, id: \.self) { rate in
                let label = frameRateTitle(rate)
                Button {
                    change(pin) { $0.frameRate = rate }
                } label: {
                    if pin.options.frameRate == rate { Label(label, systemImage: "checkmark") }
                    else { Text(label) }
                }
            }
        } label: {
            HStack(spacing: 3) {
                Image(systemName: "speedometer")
                Text(String(pin.options.frameRate.rawValue)).monospacedDigit()
            }
            .font(.system(size: 12, weight: .medium))
            .frame(width: 40, height: 24)
            .foregroundStyle(FuwaAppearance.ink)
            .contentShape(RoundedRectangle(cornerRadius: 6))
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .frame(width: 40, height: 24)
        .disabled(busy)
        .help(copy.text(.frameRateHelp))
        .accessibilityLabel(copy.text(.frameRate))
        .accessibilityValue(frameRateTitle(pin.options.frameRate))
    }

    private func frameRateTitle(_ rate: PinFrameRate) -> String {
        copy.formatted(.frameRateValue, values: ["count": String(rate.rawValue)])
    }

    private func opacityButton(_ pin: PinSnapshot) -> some View {
        let value = "\(Int((pin.options.opacity * 100).rounded()))%"
        return toolButton("circle.lefthalf.filled", help: copy.text(.opacityHelp), disabled: busy) {
            showOpacityPopover.toggle()
        }
        .accessibilityLabel(copy.text(.opacity))
        .accessibilityValue(value)
        .popover(isPresented: $showOpacityPopover, arrowEdge: .bottom) {
            slider(.opacity, display: value, range: 0.2...1, step: 0.05, value: Binding(
                get: { pin.options.opacity },
                set: { value in change(pin) { $0.opacity = value } }
            ))
        }
    }

    private func radiusButton(_ pin: PinSnapshot) -> some View {
        let value = "\(Int(pin.options.cornerRadius.rounded())) pt"
        return toolButton("app", help: copy.text(.cornerRadiusHelp), disabled: busy) {
            showRadiusPopover.toggle()
        }
        .accessibilityLabel(copy.text(.cornerRadius))
        .accessibilityValue(value)
        .popover(isPresented: $showRadiusPopover, arrowEdge: .bottom) {
            slider(.cornerRadius, display: value, range: 0...24, step: 1, value: Binding(
                get: { pin.options.cornerRadius },
                set: { value in change(pin) { $0.cornerRadius = value } }
            ))
        }
    }

    private func slider(_ title: FuwaString, display: String, range: ClosedRange<Double>,
                        step: Double, value: Binding<Double>) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Text(copy.text(title)).font(.callout.weight(.medium))
                Spacer(minLength: 0)
                Text(display).font(.callout).monospacedDigit()
                    .foregroundStyle(FuwaAppearance.lavender)
            }
            .accessibilityHidden(true)
            Slider(value: value, in: range, step: step)
                .controlSize(.small)
                .tint(FuwaAppearance.lavender)
                .accessibilityLabel(copy.text(title))
                .accessibilityValue(display)
        }
        .frame(width: 176)
        .padding(12)
        .fuwaLightSurface()
    }

    private func toolButton(
        _ symbol: String,
        help: String,
        active: Bool = false,
        disabled: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .medium))
                .frame(width: 24, height: 24)
                .contentShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(ToolbarButtonStyle(active: active))
        .disabled(disabled)
        .help(help)
        .fuwaLinkCursor()
    }

    private func change(_ pin: PinSnapshot, _ update: (inout PinOptions) -> Void) {
        var options = pin.options
        update(&options)
        model.setPinOptions(options, for: pin.id)
    }
}

private struct ToolbarButtonStyle: ButtonStyle {
    let active: Bool
    @Environment(\.isEnabled) private var isEnabled
    @State private var hovered = false

    func makeBody(configuration: Configuration) -> some View {
        let highlighted = isEnabled && (configuration.isPressed || hovered)
        return configuration.label
            .foregroundStyle(highlighted ? .white : active ? FuwaAppearance.lavender : FuwaAppearance.ink)
            .background(highlighted ? FuwaAppearance.lavender : active ? FuwaAppearance.wash : .clear,
                        in: Circle())
            .opacity(!isEnabled ? 0.4 : configuration.isPressed ? 0.76 : 1)
            .modifier(FuwaKeyboardFocus(cornerRadius: 12))
            .onHover { hovered = $0 }
    }
}
