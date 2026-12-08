import Foundation
import OSLog
import ServiceManagement

enum LaunchAtLoginError: LocalizedError, Equatable, Sendable {
    case requiresApproval
    case notInApplications
    case registrationFailed(domain: String, code: Int)

    var errorDescription: String? {
        switch self {
        case .requiresApproval:
            "macOS needs you to approve Fuwa in System Settings → General → Login Items."
        case .notInApplications:
            "Launch at Login is unavailable for this copy of Fuwa. Move Fuwa to Applications and try again."
        case .registrationFailed(_, let code):
            "macOS could not update Launch at Login (\(code)). Manage Fuwa in System Settings → General → Login Items."
        }
    }
}

enum FuwaLaunchAtLoginState: Equatable, Sendable {
    case disabled
    case enabled
    case requiresApproval
    case unavailable
}

enum LaunchAtLoginServiceStatus: Equatable, Sendable {
    case notRegistered
    case enabled
    case requiresApproval
    case notFound
    case unknown
}

@MainActor
protocol LaunchAtLoginServiceClient {
    var status: LaunchAtLoginServiceStatus { get }
    func register() throws
    func unregister() throws
    func openSettings()
}

@MainActor
struct SystemLaunchAtLoginServiceClient: LaunchAtLoginServiceClient {
    var status: LaunchAtLoginServiceStatus {
        switch SMAppService.mainApp.status {
        case .notRegistered: .notRegistered
        case .enabled: .enabled
        case .requiresApproval: .requiresApproval
        case .notFound: .notFound
        @unknown default: .unknown
        }
    }

    func register() throws {
        try SMAppService.mainApp.register()
    }

    func unregister() throws {
        try SMAppService.mainApp.unregister()
    }

    func openSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }
}

@MainActor
struct LaunchAtLoginAgentStore {
    let bundleURL: URL
    let executableURL: URL?
    let bundleIdentifier: String
    let launchAgentsDirectory: URL
    let applicationsDirectories: [URL]
    let fileManager: FileManager

    init(
        bundleURL: URL = Bundle.main.bundleURL,
        executableURL: URL? = Bundle.main.executableURL,
        bundleIdentifier: String = Bundle.main.bundleIdentifier ?? "app.yuxino.fuwa",
        launchAgentsDirectory: URL = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents", isDirectory: true),
        applicationsDirectories: [URL] = [
            URL(fileURLWithPath: "/Applications", isDirectory: true),
            FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Applications", isDirectory: true),
        ],
        fileManager: FileManager = .default
    ) {
        self.bundleURL = bundleURL
        self.executableURL = executableURL
        self.bundleIdentifier = bundleIdentifier
        self.launchAgentsDirectory = launchAgentsDirectory
        self.applicationsDirectories = applicationsDirectories
        self.fileManager = fileManager
    }

    var plistURL: URL {
        launchAgentsDirectory.appendingPathComponent("\(bundleIdentifier).plist", isDirectory: false)
    }

    var isInstalledInApplications: Bool {
        guard bundleURL.pathExtension == "app" else { return false }
        let resolvedBundlePath = normalizedPath(for: bundleURL)
        return applicationsDirectories.contains { directory in
            let prefix = normalizedDirectoryPrefix(for: directory)
            return resolvedBundlePath.hasPrefix(prefix)
        }
    }

    var isInstalled: Bool {
        guard let currentExecutablePath = resolvedExecutablePath,
              fileManager.fileExists(atPath: plistURL.path),
              let data = try? Data(contentsOf: plistURL),
              let raw = try? PropertyListSerialization.propertyList(
                  from: data,
                  options: [],
                  format: nil
              ) as? [String: Any],
              raw["Label"] as? String == bundleIdentifier,
              let arguments = raw["ProgramArguments"] as? [String],
              let configuredExecutable = arguments.first
        else {
            return false
        }

        // A plist that names this executable but does not load at login must
        // not show the setting as on. launchd ignores the agent when
        // RunAtLoad is missing or false.
        guard raw["RunAtLoad"] as? Bool == true else { return false }

        let resolvedConfiguredPath = normalizedPath(for: URL(fileURLWithPath: configuredExecutable))
        return resolvedConfiguredPath == currentExecutablePath
            && fileManager.isExecutableFile(atPath: resolvedConfiguredPath)
    }

    func install() throws {
        guard isInstalledInApplications else {
            throw LaunchAtLoginError.notInApplications
        }
        guard let executablePath = resolvedExecutablePath,
              fileManager.isExecutableFile(atPath: executablePath)
        else {
            throw CocoaError(.fileNoSuchFile)
        }

        try fileManager.createDirectory(
            at: launchAgentsDirectory,
            withIntermediateDirectories: true
        )

        let plist: [String: Any] = [
            "Label": bundleIdentifier,
            "ProgramArguments": [executablePath, LaunchAtLoginController.launchedAtLoginArgument],
            "RunAtLoad": true,
            "LimitLoadToSessionType": "Aqua",
            "ProcessType": "Interactive",
            "AssociatedBundleIdentifiers": [bundleIdentifier],
        ]

        let data = try PropertyListSerialization.data(
            fromPropertyList: plist,
            format: .xml,
            options: 0
        )
        try data.write(to: plistURL, options: .atomic)
        try fileManager.setAttributes([.posixPermissions: 0o644], ofItemAtPath: plistURL.path)
    }

    func remove() throws {
        guard fileManager.fileExists(atPath: plistURL.path) else { return }
        try fileManager.removeItem(at: plistURL)
    }

    private var resolvedExecutablePath: String? {
        guard let executableURL else { return nil }
        return normalizedPath(for: executableURL)
    }

    private func normalizedPath(for url: URL) -> String {
        url.resolvingSymlinksInPath().standardizedFileURL.path
    }

    private func normalizedDirectoryPrefix(for url: URL) -> String {
        let path = normalizedPath(for: url)
        return path.hasSuffix("/") ? path : path + "/"
    }
}

@MainActor
final class LaunchAtLoginController {
    static let launchedAtLoginArgument = "--launched-at-login"
    private static let logger = Logger(subsystem: "app.yuxino.fuwa", category: "LaunchAtLogin")

    private let service: any LaunchAtLoginServiceClient
    private let agentStore: LaunchAtLoginAgentStore

    init(
        service: any LaunchAtLoginServiceClient = SystemLaunchAtLoginServiceClient(),
        agentStore: LaunchAtLoginAgentStore = LaunchAtLoginAgentStore()
    ) {
        self.service = service
        self.agentStore = agentStore
    }

    var state: FuwaLaunchAtLoginState {
        switch service.status {
        case .enabled:
            .enabled
        case .requiresApproval:
            .requiresApproval
        case .notRegistered:
            agentStore.isInstalled ? .enabled : .disabled
        case .notFound, .unknown:
            if agentStore.isInstalled {
                .enabled
            } else if agentStore.isInstalledInApplications {
                .disabled
            } else {
                .unavailable
            }
        }
    }

    @discardableResult
    func setEnabled(_ enabled: Bool) throws -> FuwaLaunchAtLoginState {
        if enabled {
            return try enableLaunchAtLogin()
        } else {
            return try disableLaunchAtLogin()
        }
    }

    func openSettings() {
        service.openSettings()
    }

    private func enableLaunchAtLogin() throws -> FuwaLaunchAtLoginState {
        let initialStatus = service.status
        switch initialStatus {
        case .enabled:
            try? agentStore.remove()
            return .enabled
        case .requiresApproval:
            try? agentStore.remove()
            return .requiresApproval
        case .notRegistered, .notFound, .unknown:
            do {
                try service.register()
                let refreshedStatus = service.status
                if refreshedStatus == .enabled {
                    try? agentStore.remove()
                    return .enabled
                }
                if refreshedStatus == .requiresApproval {
                    try? agentStore.remove()
                    return .requiresApproval
                }
                Self.logger.notice(
                    "SMAppService.mainApp.register() returned without activating (initial=\(String(describing: initialStatus), privacy: .public), after=\(String(describing: refreshedStatus), privacy: .public)); attempting user LaunchAgent fallback."
                )
            } catch {
                let nsError = error as NSError
                Self.logger.notice(
                    "SMAppService.mainApp.register() failed (initial=\(String(describing: initialStatus), privacy: .public), domain=\(nsError.domain, privacy: .public), code=\(nsError.code)): \(nsError.localizedDescription, privacy: .public); attempting user LaunchAgent fallback."
                )
            }
        }

        guard agentStore.isInstalledInApplications else {
            Self.logger.error(
                "Launch at Login unavailable because bundle is outside Applications."
            )
            throw LaunchAtLoginError.notInApplications
        }

        do {
            try agentStore.install()
            Self.logger.info("Enabled Launch at Login using user LaunchAgent fallback.")
            return .enabled
        } catch let loginError as LaunchAtLoginError {
            throw loginError
        } catch {
            let nsError = error as NSError
            Self.logger.error(
                "User LaunchAgent fallback failed (domain=\(nsError.domain, privacy: .public), code=\(nsError.code)): \(nsError.localizedDescription, privacy: .public)"
            )
            throw LaunchAtLoginError.registrationFailed(domain: nsError.domain, code: nsError.code)
        }
    }

    private func disableLaunchAtLogin() throws -> FuwaLaunchAtLoginState {
        let initialStatus = service.status
        if initialStatus == .enabled || initialStatus == .requiresApproval {
            do {
                try service.unregister()
            } catch {
                let nsError = error as NSError
                Self.logger.error(
                    "SMAppService.mainApp.unregister() failed (domain=\(nsError.domain, privacy: .public), code=\(nsError.code)): \(nsError.localizedDescription, privacy: .public)"
                )
                throw LaunchAtLoginError.registrationFailed(domain: nsError.domain, code: nsError.code)
            }
        }

        do {
            try agentStore.remove()
        } catch {
            let nsError = error as NSError
            Self.logger.error(
                "Removing user LaunchAgent failed (domain=\(nsError.domain, privacy: .public), code=\(nsError.code)): \(nsError.localizedDescription, privacy: .public)"
            )
            throw LaunchAtLoginError.registrationFailed(domain: nsError.domain, code: nsError.code)
        }

        return state
    }
}
