import AppKit
import FuwaCore
import ScreenCaptureKit
import SwiftUI

struct FuwaWindowChoice: Identifiable, Sendable {
    var id: CGWindowID { intent.descriptor.id }
    let title: String
    let applicationName: String
    let bundleIdentifier: String?
    let intent: TargetIntentSnapshot

    @MainActor
    static func available() async throws -> [Self] {
        guard CGPreflightScreenCaptureAccess() else {
            throw TargetResolutionError.screenRecordingPermissionDenied
        }
        let content = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: true)
        try Task.checkCancellation()
        guard CGPreflightScreenCaptureAccess() else {
            throw PinCoordinatorError.screenRecordingRevoked
        }
        let inventory = try WindowInventory.capture()
        let context = SelectionContext(selfProcessID: ProcessInfo.processInfo.processIdentifier,
                                       displayBounds: inventory.activeDisplayBounds)
        let byID = Dictionary(content.windows.map { ($0.windowID, $0) }, uniquingKeysWith: { first, _ in first })
        return inventory.orderedWindows.compactMap { descriptor in
            guard SelectionPolicy.intentWindow(in: [descriptor], context: context) != nil,
                  let window = byID[descriptor.id] else { return nil }
            let app = window.owningApplication?.applicationName ?? descriptor.ownerName ?? "App"
            let title = window.title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return Self(title: title.isEmpty ? app : title, applicationName: app,
                        bundleIdentifier: descriptor.ownerBundleIdentifier,
                        intent: TargetIntentSnapshot(descriptor: descriptor, coordinateSpace: inventory.coordinateSpace))
        }
    }
}

/// Keep matching rows across selection and pin changes, in the original window order.
struct WindowPickerSearch {
    var choices: [FuwaWindowChoice] = [] { didSet { refilter() } }
    var query = "" { didSet { refilter() } }
    private(set) var rows: [FuwaWindowChoice] = []

    mutating func refilter() {
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        rows = query.isEmpty ? choices : choices.filter {
            "\($0.applicationName) \($0.title)".localizedStandardContains(query)
        }
    }
}

/// Keep the keyboard target tied to the actual source identity as rows filter or refresh.
struct WindowPickerResults {
    let rows: [FuwaWindowChoice]
    let pinned: Set<CGWindowID>
    private let selectable: [CGWindowID]
    private let selection: Int?

    init(rows: [FuwaWindowChoice], pinned: Set<CGWindowID>, preferred: CGWindowID?) {
        self.rows = rows
        self.pinned = pinned
        let available = rows.map(\.id).filter { !pinned.contains($0) }
        selectable = available
        selection = preferred.flatMap { available.firstIndex(of: $0) } ?? available.indices.first
    }

    var selectedID: CGWindowID? { selection.map { selectable[$0] } }

    func moving(down: Bool) -> CGWindowID? {
        guard let selection else { return nil }
        return selectable[min(max(0, selection + (down ? 1 : -1)), selectable.count - 1)]
    }
}

@MainActor
struct WindowPickerView: View {
    @ObservedObject var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var loading = true
    @State private var search = WindowPickerSearch()
    @State private var error: String?
    @ObservedObject private var thumbnails: WindowThumbnailController
    @State private var refreshTask: Task<Void, Never>?
    @State private var refreshRevision = UUID()
    @State private var preferredID: CGWindowID?
    private var copy: FuwaCopy { model.copy }
    @State private var replacementID: UUID?
    private var keyboardHelp: String { copy.text(replacementID == nil ? .pickerKeyboardHelp : .replaceSourceKeyboardHelp) }
    private var confirmation: String { copy.text(replacementID == nil ? .pickerPin : .replaceSourceConfirm) }
    private var heading: String {
        guard let replacementID, let pin = model.pins.first(where: { $0.id == replacementID }) else {
            return copy.text(.chooseWindow)
        }
        return copy.formatted(.replaceSourceTitle, values: ["title": pin.displayTitle(in: model.pins)])
    }

    init(model: AppModel) {
        self.model = model
        self.thumbnails = model.windowThumbnails
        _replacementID = State(initialValue: model.replacementPinID)
    }

    private var results: WindowPickerResults {
        WindowPickerResults(rows: search.rows, pinned: Set(model.pins.map(\.sourceWindowID)),
                            preferred: preferredID)
    }

    private var busy: Bool { model.isPinningFrontWindow || model.isClearingAll }

    var body: some View {
        let results = results
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    Text(heading)
                        .lineLimit(1).truncationMode(.middle).help(heading)
                        .font(.title3.weight(.semibold))
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    if replacementID == nil, results.selectedID != nil {
                        Text(keyboardHelp)
                            .font(.callout).foregroundStyle(FuwaAppearance.secondaryText)
                    }
                }
                HStack(spacing: 8) {
                    WindowSearchField(
                        prompt: copy.text(.searchWindows), hint: keyboardHelp,
                        text: $search.query, move: { preferredID = self.results.moving(down: $0) },
                        submit: pinSelection, cancel: cancel
                    )
                    .frame(height: 30)
                    FuwaIconButton(symbol: "arrow.clockwise", label: copy.text(.refreshWindows),
                                   isBusy: loading, action: refresh)
                        .keyboardShortcut("r", modifiers: .command)
                        .help("\(copy.text(.refreshWindows))  ⌘R")
                }
            }
            .padding(.horizontal, 20).padding(.top, 18).padding(.bottom, 10)
            if loading {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityLabel(copy.text(.refreshWindows))
            } else if let error {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle").font(.title2)
                        .foregroundStyle(FuwaAppearance.warning)
                        .accessibilityHidden(true)
                    Text(error).multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    if model.screenRecordingPermission != .granted {
                        Button(copy.text(model.screenRecordingPermission == .unknown ? .allowScreenRecording : .openSettings),
                               action: model.requestScreenRecordingPermission)
                            .buttonStyle(FuwaPrimaryButtonStyle(expands: false))
                    }
                    Button(copy.text(.refreshWindows), action: refresh)
                        .buttonStyle(FuwaQuietButtonStyle())
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if results.rows.isEmpty {
                Label(copy.text(.noWindowsFound), systemImage: "magnifyingglass")
                    .foregroundStyle(FuwaAppearance.secondaryText)
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 2) {
                            ForEach(results.rows) { choice in
                                row(choice, pinned: results.pinned.contains(choice.id),
                                    selected: results.selectedID == choice.id)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                    }
                    .onChange(of: results.selectedID, initial: true) { _, selected in
                        if let selected { proxy.scrollTo(selected) }
                    }
                }
            }
            Divider()
            HStack(spacing: 8) {
                if replacementID == nil {
                    Button(action: model.beginRegionCapture) {
                        Label(copy.text(.selectRegion), systemImage: "rectangle.dashed")
                    }
                    .buttonStyle(FuwaPlainButtonStyle())
                    .disabled(busy || model.isCapturingRegion)
                    .help(copy.text(.regionShortcutNote))
                    if model.regionCaptureShortcutIsActive {
                        FuwaKeyCaps(shortcut: model.regionCaptureShortcut)
                    }
                } else if results.selectedID != nil {
                    Text(keyboardHelp)
                        .font(.callout).foregroundStyle(FuwaAppearance.secondaryText)
                }
                Spacer()
                Button(copy.text(.cancel), action: cancel)
                    .buttonStyle(FuwaQuietButtonStyle())
                    .keyboardShortcut(.cancelAction)
            }
            .padding(.horizontal, 18).padding(.vertical, 12)
        }
        .frame(width: 532, height: 436)
        .fuwaLightSurface()
        .onAppear {
            thumbnails.start()
            refresh()
        }
        .onDisappear(perform: stopPickerWork)
        .onReceive(NotificationCenter.default.publisher(for: NSLocale.currentLocaleDidChangeNotification)) { _ in
            search.refilter()
        }
        .onChange(of: thumbnails.privacyInvalidated) { _, invalidated in
            if invalidated { cancel() }
        }
        .onChange(of: model.screenRecordingPermission) { _, permission in
            if permission == .granted, error != nil { refresh() }
        }
    }

    private func row(_ choice: FuwaWindowChoice, pinned: Bool, selected: Bool) -> some View {
        let content = HStack(spacing: 12) {
            ZStack {
                FuwaApplicationIcon(bundleIdentifier: choice.bundleIdentifier, applicationName: choice.applicationName, size: 24)
                WindowThumbnailView(controller: thumbnails, descriptor: choice.intent.descriptor)
            }
            .frame(width: 80, height: 50)
            .background(FuwaAppearance.sidebar)
            .clipShape(RoundedRectangle(cornerRadius: 5))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(FuwaAppearance.border))
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(choice.title).font(.body.weight(.medium)).lineLimit(1).truncationMode(.middle)
                if choice.title != choice.applicationName {
                    Text(choice.applicationName).font(.callout)
                        .foregroundStyle(FuwaAppearance.secondaryText).lineLimit(1)
                }
            }
            Spacer(minLength: 4)
            if pinned {
                Label(copy.text(.pickerPinned), systemImage: "checkmark")
                    .foregroundStyle(FuwaAppearance.success).fixedSize()
            } else if selected {
                HStack(spacing: 6) {
                    Text(confirmation)
                    Image(systemName: "return").accessibilityHidden(true)
                }
                .font(.callout.weight(.semibold))
                .foregroundStyle(FuwaAppearance.lavender).fixedSize()
            } else {
                Image(systemName: replacementID == nil ? "pin" : "arrow.triangle.2.circlepath").foregroundStyle(FuwaAppearance.secondaryText)
                    .accessibilityLabel(confirmation)
            }
        }
        .padding(.vertical, 8).padding(.leading, 8).padding(.trailing, 14)
        .contentShape(Rectangle())
        return Group {
            if pinned {
                content.accessibilityElement(children: .combine)
            } else {
                Button { pin(choice) } label: { content }
                    .buttonStyle(FuwaRowButtonStyle(selected: selected))
                    .accessibilityAddTraits(selected ? .isSelected : [])
                    .disabled(busy)
            }
        }
        .help(choice.title)
        .onAppear { thumbnails.request(choice.intent.descriptor) }
        .onDisappear { thumbnails.release(choice.intent.descriptor) }
    }

    private func pinSelection() {
        let results = results
        if let choice = results.rows.first(where: { $0.id == results.selectedID }) { pin(choice) }
    }

    private func pin(_ choice: FuwaWindowChoice) {
        guard thumbnails.isActive, !busy, !model.pins.contains(where: { $0.sourceWindowID == choice.id }) else { return }
        stopPickerWork()
        if let replacementID {
            model.replaceSource(replacementID, with: choice)
        } else {
            model.pinWindow(choice)
        }
        dismiss()
    }

    private func cancel() {
        stopPickerWork()
        dismiss()
    }

    private func refresh() {
        guard thumbnails.isActive else { return }
        refreshTask?.cancel()
        let revision = UUID()
        refreshRevision = revision
        thumbnails.reset()
        search.choices = []
        loading = true
        error = nil
        refreshTask = Task { @MainActor in
            defer { if refreshRevision == revision { loading = false } }
            do {
                let result = try await thumbnails.loadWindowChoices(using: FuwaWindowChoice.available)
                guard !Task.isCancelled, thumbnails.isActive, refreshRevision == revision else { return }
                search.choices = result
            } catch {
                guard !Task.isCancelled, thumbnails.isActive, refreshRevision == revision else { return }
                if case TargetResolutionError.screenRecordingPermissionDenied = error,
                   model.screenRecordingPermission == .granted {
                    model.report(PinCoordinatorError.screenRecordingRevoked)
                    return
                }
                self.error = FuwaErrorMessage.localizedDescription(for: error, language: copy.language)
            }
        }
    }

    private func stopPickerWork() {
        refreshRevision = UUID()
        refreshTask?.cancel()
        refreshTask = nil
        thumbnails.stop()
        search.choices = []
    }
}

/// Intercept only the field editor's navigation commands. The input method
/// gets first use of arrows and Return while composing Chinese or Japanese.
struct WindowSearchField: NSViewRepresentable {
    let prompt: String
    let hint: String
    @Binding var text: String
    let move: (Bool) -> Void
    let submit: () -> Void
    let cancel: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(field: self) }

    func makeNSView(context: Context) -> NSSearchField {
        let field = PickerSearchField()
        field.controlSize = .large
        field.setAccessibilityIdentifier("window-picker-search")
        field.delegate = context.coordinator
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return field
    }

    func updateNSView(_ field: NSSearchField, context: Context) {
        context.coordinator.field = self
        field.placeholderString = prompt
        field.setAccessibilityLabel(prompt)
        field.setAccessibilityHelp(hint)
        if field.stringValue != text, field.currentEditor() == nil { field.stringValue = text }
    }

    private final class PickerSearchField: NSSearchField {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            window?.initialFirstResponder = self
            window?.makeFirstResponder(self)
            // A sheet can still be attaching when AppKit calls this hook.
            DispatchQueue.main.async { [weak self] in
                guard let self, let window = self.window,
                      window.firstResponder === window || window.firstResponder == nil else { return }
                window.makeFirstResponder(self)
            }
        }
    }

    @MainActor final class Coordinator: NSObject, NSSearchFieldDelegate {
        var field: WindowSearchField
        init(field: WindowSearchField) { self.field = field }

        func controlTextDidChange(_ notification: Notification) {
            if let control = notification.object as? NSSearchField { field.text = control.stringValue }
        }

        func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
            guard !textView.hasMarkedText() else { return false }
            switch commandSelector {
            case #selector(NSResponder.moveDown(_:)): field.move(true)
            case #selector(NSResponder.moveUp(_:)): field.move(false)
            case #selector(NSResponder.insertNewline(_:)): field.submit()
            case #selector(NSResponder.cancelOperation(_:)): field.cancel()
            default: return false
            }
            return true
        }
    }
}
