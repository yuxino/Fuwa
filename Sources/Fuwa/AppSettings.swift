import Foundation
import FuwaCore

@MainActor
final class AppSettingsStore {
    private enum Key {
        static let language = "language"
        static let keepInDock = "keepInDock"
        static let shortcut = "shortcut"
        static let visibilityShortcut = "visibilityShortcut"
        static let regionCaptureShortcut = "regionCaptureShortcut"
        static let holdToHideEnabled = "holdToHideEnabled"
        static let applicationFrameRates = "applicationFrameRates"
        static let didRequestScreenRecording = "didRequestScreenRecording"
        static let hasSeenGuide = "hasSeenGuide"
    }

    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var language: FuwaLanguagePreference {
        get { FuwaLanguagePreference(rawValue: defaults.string(forKey: Key.language) ?? "") ?? .system }
        set { defaults.set(newValue.rawValue, forKey: Key.language) }
    }

    // Existing installations retain their regular-app presentation by default.
    var keepInDock: Bool {
        get { defaults.object(forKey: Key.keepInDock) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.keepInDock) }
    }

    var holdToHideEnabled: Bool {
        get { defaults.bool(forKey: Key.holdToHideEnabled) }
        set { defaults.set(newValue, forKey: Key.holdToHideEnabled) }
    }

    var shortcut: KeyboardShortcut {
        get {
            guard
                let data = defaults.data(forKey: Key.shortcut),
                let shortcut = try? decoder.decode(KeyboardShortcut.self, from: data),
                shortcut.validationError == nil
            else {
                return .defaultPin
            }
            return shortcut
        }
        set {
            guard newValue.validationError == nil,
                  let data = try? encoder.encode(newValue) else {
                return
            }
            defaults.set(data, forKey: Key.shortcut)
        }
    }

    var didRequestScreenRecording: Bool {
        get { defaults.bool(forKey: Key.didRequestScreenRecording) }
        set { defaults.set(newValue, forKey: Key.didRequestScreenRecording) }
    }

    var hasSeenGuide: Bool {
        get { defaults.bool(forKey: Key.hasSeenGuide) }
        set { defaults.set(newValue, forKey: Key.hasSeenGuide) }
    }

    var visibilityShortcut: KeyboardShortcut {
        get {
            guard let data = defaults.data(forKey: Key.visibilityShortcut),
                  let shortcut = try? decoder.decode(KeyboardShortcut.self, from: data),
                  shortcut.validationError == nil else { return .defaultVisibility }
            return shortcut
        }
        set {
            guard newValue.validationError == nil, let data = try? encoder.encode(newValue) else { return }
            defaults.set(data, forKey: Key.visibilityShortcut)
        }
    }

    var regionCaptureShortcut: KeyboardShortcut {
        get {
            guard let data = defaults.data(forKey: Key.regionCaptureShortcut),
                  let shortcut = try? decoder.decode(KeyboardShortcut.self, from: data),
                  shortcut.validationError == nil else { return .defaultRegionCapture }
            return shortcut
        }
        set {
            guard newValue.validationError == nil, let data = try? encoder.encode(newValue) else { return }
            defaults.set(data, forKey: Key.regionCaptureShortcut)
        }
    }

    func frameRate(for bundleIdentifier: String?) -> PinFrameRate {
        guard let bundleIdentifier,
              let value = defaults.dictionary(forKey: Key.applicationFrameRates)?[bundleIdentifier] as? Int,
              let rate = PinFrameRate(rawValue: value) else { return .thirty }
        return rate
    }

    func setFrameRate(_ frameRate: PinFrameRate, for bundleIdentifier: String?) {
        guard let bundleIdentifier, !bundleIdentifier.isEmpty else { return }
        var rates = defaults.dictionary(forKey: Key.applicationFrameRates) ?? [:]
        rates[bundleIdentifier] = frameRate.rawValue
        defaults.set(rates, forKey: Key.applicationFrameRates)
    }
}
