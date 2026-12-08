import AppKit
import FuwaCore

// Copies at different paths still share the shortcut and manage floating
// mirrors. Acquire ownership before constructing any controllers or panels.
let supportDirectory = try FileManager.default.url(
    for: .applicationSupportDirectory,
    in: .userDomainMask,
    appropriateFor: nil,
    create: true
).appendingPathComponent("Fuwa", isDirectory: true)
try FileManager.default.createDirectory(at: supportDirectory, withIntermediateDirectories: true)

@discardableResult
func activateOtherFuwa(requiresFinishedLaunch: Bool) -> Bool {
    let bundleIdentifier = Bundle.main.bundleIdentifier ?? "app.yuxino.fuwa"
    guard let existing = NSRunningApplication.runningApplications(withBundleIdentifier: bundleIdentifier)
        .first(where: { application in
            application.processIdentifier != ProcessInfo.processInfo.processIdentifier
                && !application.isTerminated
                && (!requiresFinishedLaunch || application.isFinishedLaunching)
        }) else {
        return false
    }
    existing.activate(options: [])
    return true
}

guard let instanceLock = try SingleInstanceLock(
    url: supportDirectory.appendingPathComponent("running.lock")
) else {
    // The running copy already holds the lock. Bring it forward instead of
    // quitting this launch with no visible change.
    activateOtherFuwa(requiresFinishedLaunch: false)
    exit(0)
}

// Also respect an already-running older build that predates the lock.
if activateOtherFuwa(requiresFinishedLaunch: true) {
    exit(0)
}

let application = NSApplication.shared
let applicationDelegate = AppDelegate()
application.delegate = applicationDelegate
// Honor the saved Dock preference at startup, including login-item launches.
FuwaDockPresence.update(keepInDock: AppSettingsStore().keepInDock)

withExtendedLifetime((applicationDelegate, instanceLock)) {
    application.run()
}
