import AppKit
import SwiftUI

/// One shared title bar keeps pin actions visible without a persistent sidebar.
@MainActor
struct MainView: View {
    @ObservedObject var model: AppModel
    private var copy: FuwaCopy { model.copy }
    private var title: String {
        switch model.route {
        case .pins: model.pins.isEmpty ? copy.text(.appName) : copy.pinsCount(model.pins.count)
        case .settings: copy.text(.settings)
        case .guide: copy.text(.gettingStarted)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Text(title).font(.headline).lineLimit(1)
                    .padding(.horizontal, 128)
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: 0) {
                    if model.route != .pins {
                        FuwaIconButton(symbol: "chevron.backward", label: copy.text(.manageWindows),
                                       action: model.showPins)
                            .keyboardShortcut("1", modifiers: .command)
                            .padding(.leading, 78)
                    }
                    Spacer(minLength: 0)
                    FuwaIconButton(symbol: "questionmark.circle", label: copy.text(.gettingStarted),
                                   action: model.showGuide)
                        .foregroundStyle(model.route == .guide ? FuwaAppearance.lavender : FuwaAppearance.secondaryText)
                        .keyboardShortcut("/", modifiers: .command)
                    FuwaIconButton(symbol: "gearshape", label: copy.text(.settings),
                                   action: model.showSettings)
                        .foregroundStyle(model.route == .settings ? FuwaAppearance.lavender : FuwaAppearance.secondaryText)
                        .keyboardShortcut(",", modifiers: .command)
                        .help("\(copy.text(.settings))  ⌘,")
                }
                .padding(.trailing, 10)
            }
            .frame(height: 42)
            if let notice = model.notice {
                FuwaNoticeView(notice: notice, copy: copy, onDismiss: model.dismissNotice)
                    .padding(.horizontal, 18).padding(.bottom, 8)
            }
            switch model.route {
            case .guide: Divider(); GettingStartedView(model: model)
            case .settings: Divider(); SettingsView(model: model)
            case .pins: PinsView(model: model)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea(.container, edges: .top)
        .fuwaLightSurface()
        .environment(\.locale, Locale(identifier: copy.language.localeIdentifier))
        .sheet(isPresented: Binding(get: { model.isChoosingWindow }, set: { model.setWindowPickerPresented($0) })) {
            WindowPickerView(model: model)
        }
    }
}
