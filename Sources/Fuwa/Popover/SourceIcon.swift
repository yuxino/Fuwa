import AppKit
import Combine

/// One slot per source application. The picker and the manager share the
/// result, and SwiftUI only observes the slot for its own row.
@MainActor
final class SourceIcon: ObservableObject {
    private static let cache: NSCache<NSString, SourceIcon> = {
        let cache = NSCache<NSString, SourceIcon>()
        cache.countLimit = 96
        return cache
    }()
    // IconServices can wait indefinitely for an XPC reply. Limit outstanding
    // system calls to one and keep this work off the UI and capture queues.
    private static let worker = DispatchQueue(label: "app.yuxino.fuwa.icons", qos: .utility)

    @Published private(set) var image: NSImage?
    private var load: (@Sendable () -> Data?)?

    init(load: @escaping @Sendable () -> Data?) {
        self.load = load
    }

    static func cached(bundleIdentifier: String?, name: String) -> SourceIcon {
        let key = (bundleIdentifier.map { "bundle:" + $0 } ?? "name:" + name) as NSString
        if let existing = cache.object(forKey: key) { return existing }
        let slot = SourceIcon { iconData(bundleIdentifier: bundleIdentifier, name: name) }
        cache.setObject(slot, forKey: key)
        return slot
    }

    func start(on queue: DispatchQueue = worker) {
        guard let load else { return }
        self.load = nil
        queue.async { [weak self] in
            guard self != nil else { return }
            let data = autoreleasepool(invoking: load)
            guard let data else { return }
            DispatchQueue.main.async { [weak self] in
                self?.image = NSImage(data: data)
            }
        }
    }

    private nonisolated static func iconData(bundleIdentifier: String?, name: String) -> Data? {
        let workspace = NSWorkspace.shared
        let running = workspace.runningApplications.first {
            if let bundleIdentifier { return $0.bundleIdentifier == bundleIdentifier }
            return $0.localizedName == name
        }
        guard let url = running?.bundleURL ?? bundleIdentifier.flatMap({ workspace.urlForApplication(withBundleIdentifier: $0) }),
              let bundle = Bundle(url: url),
              bundle.object(forInfoDictionaryKey: "CFBundleIconFile") != nil ||
              bundle.object(forInfoDictionaryKey: "CFBundleIconName") != nil ||
              bundle.url(forResource: "Assets", withExtension: "car") != nil else { return nil }
        let icon = running?.icon ?? workspace.icon(forFile: url.path)
        // Resolve any lazy image representations here. Only immutable bytes
        // cross to AppKit's main thread, never a live or shared NSImage.
        var rect = NSRect(x: 0, y: 0, width: 96, height: 96)
        guard let bitmap = icon.cgImage(forProposedRect: &rect, context: nil, hints: nil) else { return nil }
        return NSBitmapImageRep(cgImage: bitmap).representation(using: .png, properties: [:])
    }
}
