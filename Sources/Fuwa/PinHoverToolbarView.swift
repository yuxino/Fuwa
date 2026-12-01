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
                capsule(pin, compact: false)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .background(FuwaAppearance.canvas.opacity(0.97), in: Capsule())
                    .overlay(Capsule().strokeBorder(FuwaAppearance.border, lineWidth: 1))
                capsule(pin, compact: true)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .background(FuwaAppearance.canvas.opacity(0.97), in: Capsule())
                    .overlay(Capsule().strokeBorder(FuwaAppearance.border, lineWidth: 1))
                minimalCapsule(pin)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 4)
                    .background(FuwaAppearance.canvas.opacity(0.97), in: Capsule())
                    .overlay(Capsule().strokeBorder(FuwaAppearance.border, lineWidth: 1))
            }
            .shadow(color: Color.black.opacity(0.22), radius: 6, y: 2)
            .accessibilityElement(children: .contain)
        }
    }

    private func minimalCapsule(_ pin: PinSnapshot) -> some View {
        HStack(spacing: 0) {
            playbackButton(pin)
            toolButton("xmark", help: copy.text(.removeExplanation), disabled: busy) {
                model.unpin(pin.id)
            }
            .accessibilityLabel(copy.text(.unpin))
            toolButton("ellipsis", help: copy.text(.showControls), disabled: busy) {
                model.showControls(pin.id)
            }
            .accessibilityLabel(copy.text(.showControls))
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private func capsule(_ pin: PinSnapshot, compact: Bool) -> some View {
        HStack(spacing: compact ? 1 : 3) {
            playbackButton(pin)
            if !compact {
                frameRateMenu(pin)
                opacityButton(pin)
                radiusButton(pin)
            }
            toolButton(
                pin.options.spaceScope == .allSpaces ? "square.on.square" : "square",
                help: copy.text(.spaceScopeHelp),
                active: pin.options.spaceScope == .allSpaces,
                disabled: busy
            ) {
                change(pin) { $0.spaceScope = $0.spaceScope == .allSpaces ? .currentSpace : .allSpaces }
            }
            .accessibilityLabel(copy.text(.showInSpaces))
            toolButton(
                "pin.fill",
                help: copy.text(.alwaysOnTopHelp),
                active: pin.options.alwaysOnTop,
                disabled: busy
            ) {
                change(pin) { $0.alwaysOnTop.toggle() }
            }
            .accessibilityLabel(copy.text(.alwaysOnTop))
            toolButton("xmark", help: copy.text(.removeExplanation), disabled: busy) {
                model.unpin(pin.id)
            }
            .accessibilityLabel(copy.text(.unpin))
            toolButton("ellipsis", help: copy.text(.showControls), disabled: busy) {
                model.showControls(pin.id)
            }
            .accessibilityLabel(copy.text(.showControls))
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private func playbackButton(_ pin: PinSnapshot) -> some View {
        let canPlay = pin.canFreeze || pin.canResume
        return toolButton(
            pin.canFreeze ? "pause.fill" : "play.fill",
            help: copy.text(pin.canFreeze ? .freezeNote : .resumeNote),
            disabled: busy || !canPlay || pin.isAwaitingFreshFrame
        ) {
            if pin.canFreeze { model.freeze(pin.id) } else { model.resume(pin.id) }
        }
        .accessibilityLabel(copy.text(pin.canFreeze ? .freeze : .resume))
    }

    private func frameRateMenu(_ pin: PinSnapshot) -> some View {
        Menu {
            ForEach(PinFrameRate.allCases, id: \.self) { rate in
                Button {
                    change(pin) { $0.frameRate = rate }
                } label: {
                    if pin.options.frameRate == rate {
                        Label(String(rate.rawValue), systemImage: "checkmark")
                    } else {
                        Text(String(rate.rawValue))
                    }
                }
            }
        } label: {
            Image(systemName: "speedometer")
                .font(.system(size: 12, weight: .medium))
                .frame(width: 24, height: 24)
                .foregroundStyle(FuwaAppearance.secondaryText)
                .contentShape(RoundedRectangle(cornerRadius: 6))
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .frame(width: 24, height: 24)
        .disabled(busy)
        .help(copy.text(.frameRateHelp))
        .accessibilityLabel(copy.text(.frameRate))
        .accessibilityValue(String(pin.options.frameRate.rawValue))
    }

    private func opacityButton(_ pin: PinSnapshot) -> some View {
        toolButton("circle.lefthalf.filled", help: copy.text(.opacityHelp), disabled: busy) {
            showOpacityPopover.toggle()
        }
        .accessibilityLabel(copy.text(.opacity))
        .popover(isPresented: $showOpacityPopover, arrowEdge: .bottom) {
            VStack(alignment: .leading, spacing: 6) {
                Text(copy.text(.opacity)).font(.caption.weight(.medium))
                Slider(value: Binding(
                    get: { pin.options.opacity },
                    set: { value in change(pin) { $0.opacity = value } }
                ), in: 0.2...1, step: 0.05)
                .controlSize(.small)
                .frame(width: 150)
                .accessibilityLabel(copy.text(.opacity))
                Text("\(Int((pin.options.opacity * 100).rounded()))%")
                    .font(.caption).monospacedDigit()
                    .foregroundStyle(FuwaAppearance.secondaryText)
            }
            .padding(12)
        }
    }

    private func radiusButton(_ pin: PinSnapshot) -> some View {
        toolButton("squareshape", help: copy.text(.cornerRadiusHelp), disabled: busy) {
            showRadiusPopover.toggle()
        }
        .accessibilityLabel(copy.text(.cornerRadius))
        .popover(isPresented: $showRadiusPopover, arrowEdge: .bottom) {
            VStack(alignment: .leading, spacing: 6) {
                Text(copy.text(.cornerRadius)).font(.caption.weight(.medium))
                Slider(value: Binding(
                    get: { pin.options.cornerRadius },
                    set: { value in change(pin) { $0.cornerRadius = value } }
                ), in: 0...24, step: 1)
                .controlSize(.small)
                .frame(width: 150)
                .accessibilityLabel(copy.text(.cornerRadius))
                Text("\(Int(pin.options.cornerRadius.rounded())) pt")
                    .font(.caption).monospacedDigit()
                    .foregroundStyle(FuwaAppearance.secondaryText)
            }
            .padding(12)
        }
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
                .foregroundStyle(active ? FuwaAppearance.ink : FuwaAppearance.secondaryText)
                .background(
                    active ? FuwaAppearance.ink.opacity(0.08) : Color.clear,
                    in: RoundedRectangle(cornerRadius: 6)
                )
                .contentShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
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