import Foundation
import Testing
@testable import Fuwa

@MainActor
private final class FakeLaunchAtLoginService: LaunchAtLoginServiceClient {
    var status: LaunchAtLoginServiceStatus
    var registerHandler: () throws -> Void = {}
    var unregisterHandler: () throws -> Void = {}
    private(set) var registerCalls = 0
    private(set) var unregisterCalls = 0
    private(set) var openSettingsCalls = 0

    init(status: LaunchAtLoginServiceStatus) {
        self.status = status
    }

    func register() throws {
        registerCalls += 1
        try registerHandler()
    }

    func unregister() throws {
        unregisterCalls += 1
        try unregisterHandler()
    }

    func openSettings() {
        openSettingsCalls += 1
    }
}

@Suite(.serialized)
@MainActor
struct LaunchAtLoginTests {
    @Test func fallsBackToLaunchAgentWhenSMAppServiceReportsNotFoundInApplications() throws {
        let sandbox = try makeSandbox()
        defer { try? FileManager.default.removeItem(at: sandbox.root) }

        let service = FakeLaunchAtLoginService(status: .notFound)
        service.registerHandler = {
            throw NSError(domain: "SMAppServiceErrorDomain", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "Operation not permitted",
            ])
        }

        let store = LaunchAtLoginAgentStore(
            bundleURL: sandbox.appBundleURL,
            executableURL: sandbox.executableURL,
            bundleIdentifier: "app.yuxino.fuwa",
            launchAgentsDirectory: sandbox.launchAgentsDirectory,
            applicationsDirectories: [sandbox.applicationsDirectory]
        )
        let controller = LaunchAtLoginController(service: service, agentStore: store)

        #expect(controller.state == .disabled)

        let enabledState = try controller.setEnabled(true)
        #expect(enabledState == .enabled)
        #expect(controller.state == .enabled)
        #expect(service.registerCalls == 1)
        #expect(FileManager.default.fileExists(atPath: store.plistURL.path))

        let data = try Data(contentsOf: store.plistURL)
        let raw = try #require(
            PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any]
        )
        #expect(raw["Label"] as? String == "app.yuxino.fuwa")
        #expect(raw["RunAtLoad"] as? Bool == true)
        #expect(raw["LimitLoadToSessionType"] as? String == "Aqua")
        #expect(raw["ProcessType"] as? String == "Interactive")
        #expect(raw["AssociatedBundleIdentifiers"] as? [String] == ["app.yuxino.fuwa"])
        #expect(
            raw["ProgramArguments"] as? [String] == [
                sandbox.executableURL.resolvingSymlinksInPath().standardizedFileURL.path,
                LaunchAtLoginController.launchedAtLoginArgument,
            ]
        )

        let attributes = try FileManager.default.attributesOfItem(atPath: store.plistURL.path)
        let permissions = (attributes[.posixPermissions] as? NSNumber)?.intValue
        #expect(permissions == 0o644)

        let disabledState = try controller.setEnabled(false)
        #expect(disabledState == .disabled)
        #expect(controller.state == .disabled)
        #expect(!FileManager.default.fileExists(atPath: store.plistURL.path))
    }

    @Test func rejectsLaunchAgentFallbackOutsideApplicationsDirectories() throws {
        let sandbox = try makeSandbox(placeInApplications: false)
        defer { try? FileManager.default.removeItem(at: sandbox.root) }

        let service = FakeLaunchAtLoginService(status: .notFound)
        service.registerHandler = {
            throw NSError(domain: "SMAppServiceErrorDomain", code: 1)
        }

        let store = LaunchAtLoginAgentStore(
            bundleURL: sandbox.appBundleURL,
            executableURL: sandbox.executableURL,
            bundleIdentifier: "app.yuxino.fuwa",
            launchAgentsDirectory: sandbox.launchAgentsDirectory,
            applicationsDirectories: [sandbox.applicationsDirectory]
        )
        let controller = LaunchAtLoginController(service: service, agentStore: store)

        #expect(controller.state == .unavailable)
        #expect(throws: LaunchAtLoginError.notInApplications) {
            try controller.setEnabled(true)
        }
        #expect(!FileManager.default.fileExists(atPath: store.plistURL.path))
    }

    @Test func prefixMatchingDoesNotConfuseSiblingApplicationsDirectory() throws {
        let sandbox = try makeSandbox(placeInApplications: false, customParentName: "Applications-staging")
        defer { try? FileManager.default.removeItem(at: sandbox.root) }

        let store = LaunchAtLoginAgentStore(
            bundleURL: sandbox.appBundleURL,
            executableURL: sandbox.executableURL,
            bundleIdentifier: "app.yuxino.fuwa",
            launchAgentsDirectory: sandbox.launchAgentsDirectory,
            applicationsDirectories: [sandbox.applicationsDirectory]
        )
        #expect(!store.isInstalledInApplications)
    }

    @Test func prefersSMAppServiceAndRemovesStaleFallbackWhenSystemRegistrationSucceeds() throws {
        let sandbox = try makeSandbox()
        defer { try? FileManager.default.removeItem(at: sandbox.root) }

        let store = LaunchAtLoginAgentStore(
            bundleURL: sandbox.appBundleURL,
            executableURL: sandbox.executableURL,
            bundleIdentifier: "app.yuxino.fuwa",
            launchAgentsDirectory: sandbox.launchAgentsDirectory,
            applicationsDirectories: [sandbox.applicationsDirectory]
        )
        try store.install()
        #expect(store.isInstalled)

        let service = FakeLaunchAtLoginService(status: .notRegistered)
        service.registerHandler = { service.status = .enabled }
        service.unregisterHandler = { service.status = .notRegistered }

        let controller = LaunchAtLoginController(service: service, agentStore: store)
        #expect(controller.state == .enabled)

        let enabledState = try controller.setEnabled(true)
        #expect(enabledState == .enabled)
        #expect(service.registerCalls == 1)
        #expect(!FileManager.default.fileExists(atPath: store.plistURL.path))

        let disabledState = try controller.setEnabled(false)
        #expect(disabledState == .disabled)
        #expect(service.unregisterCalls == 1)
    }

    @Test func fallsBackWhenSMAppServiceRegisterThrowsFromNotRegistered() throws {
        let sandbox = try makeSandbox()
        defer { try? FileManager.default.removeItem(at: sandbox.root) }

        let service = FakeLaunchAtLoginService(status: .notRegistered)
        service.registerHandler = {
            throw NSError(domain: "SMAppServiceErrorDomain", code: 22)
        }

        let store = LaunchAtLoginAgentStore(
            bundleURL: sandbox.appBundleURL,
            executableURL: sandbox.executableURL,
            bundleIdentifier: "app.yuxino.fuwa",
            launchAgentsDirectory: sandbox.launchAgentsDirectory,
            applicationsDirectories: [sandbox.applicationsDirectory]
        )
        let controller = LaunchAtLoginController(service: service, agentStore: store)

        #expect(try controller.setEnabled(true) == .enabled)
        #expect(store.isInstalled)
    }

    @Test func surfacesRegistrationFailureAndOffersLoginItemsInAppModel() async throws {
        let sandbox = try makeSandbox()
        defer { try? FileManager.default.removeItem(at: sandbox.root) }

        // Block LaunchAgents directory creation with a regular file so fallback write fails.
        let blockingFile = sandbox.root.appendingPathComponent("NotADirectory", isDirectory: false)
        try Data("blocked".utf8).write(to: blockingFile)

        let service = FakeLaunchAtLoginService(status: .notFound)
        service.registerHandler = {
            throw NSError(domain: "SMAppServiceErrorDomain", code: 1)
        }

        let store = LaunchAtLoginAgentStore(
            bundleURL: sandbox.appBundleURL,
            executableURL: sandbox.executableURL,
            bundleIdentifier: "app.yuxino.fuwa",
            launchAgentsDirectory: blockingFile,
            applicationsDirectories: [sandbox.applicationsDirectory]
        )
        let controller = LaunchAtLoginController(service: service, agentStore: store)

        var thrownError: LaunchAtLoginError?
        do {
            try controller.setEnabled(true)
        } catch let error as LaunchAtLoginError {
            thrownError = error
        }

        guard case .registrationFailed(_, let code) = thrownError else {
            Issue.record("Expected LaunchAtLoginError.registrationFailed, got \(String(describing: thrownError))")
            return
        }

        for language in FuwaLanguage.allCases {
            let message = FuwaErrorMessage.localizedDescription(
                for: LaunchAtLoginError.registrationFailed(domain: NSCocoaErrorDomain, code: code),
                language: language
            )
            #expect(message.contains(String(code)))
            #expect(message != FuwaCopy(language: language).text(.errorLoginUnavailable))
        }

        var actions = FuwaAppActions()
        actions.updateLaunchAtLogin = { enabled in
            try controller.setEnabled(enabled)
        }
        let model = AppModel(launchAtLoginState: .disabled, actions: actions)
        model.setLaunchAtLogin(true)

        let deadline = ContinuousClock.now.advanced(by: .seconds(2))
        while model.isUpdatingLaunchAtLogin, ContinuousClock.now < deadline {
            try? await Task.sleep(for: .milliseconds(5))
        }

        #expect(!model.isUpdatingLaunchAtLogin)
        #expect(model.launchAtLoginState == .disabled)
        #expect(model.shouldOfferLoginItemsSettings)
        #expect(model.notice?.kind == .error)
    }

    @Test func ignoresOrphanedLaunchAgentPointingToDifferentExecutable() throws {
        let sandbox = try makeSandbox()
        defer { try? FileManager.default.removeItem(at: sandbox.root) }

        let store = LaunchAtLoginAgentStore(
            bundleURL: sandbox.appBundleURL,
            executableURL: sandbox.executableURL,
            bundleIdentifier: "app.yuxino.fuwa",
            launchAgentsDirectory: sandbox.launchAgentsDirectory,
            applicationsDirectories: [sandbox.applicationsDirectory]
        )
        try FileManager.default.createDirectory(
            at: sandbox.launchAgentsDirectory,
            withIntermediateDirectories: true
        )
        let stalePlist: [String: Any] = [
            "Label": "app.yuxino.fuwa",
            "ProgramArguments": ["/Applications/DeletedFuwa.app/Contents/MacOS/Fuwa"],
            "RunAtLoad": true,
        ]
        let data = try PropertyListSerialization.data(fromPropertyList: stalePlist, format: .xml, options: 0)
        try data.write(to: store.plistURL)

        #expect(!store.isInstalled)
    }

    @Test func ignoresLaunchAgentThatWillNotLoadAtLogin() throws {
        let sandbox = try makeSandbox()
        defer { try? FileManager.default.removeItem(at: sandbox.root) }

        let store = LaunchAtLoginAgentStore(
            bundleURL: sandbox.appBundleURL,
            executableURL: sandbox.executableURL,
            bundleIdentifier: "app.yuxino.fuwa",
            launchAgentsDirectory: sandbox.launchAgentsDirectory,
            applicationsDirectories: [sandbox.applicationsDirectory]
        )
        try FileManager.default.createDirectory(
            at: sandbox.launchAgentsDirectory,
            withIntermediateDirectories: true
        )
        let executable = sandbox.executableURL.resolvingSymlinksInPath().standardizedFileURL.path
        for runAtLoad in [false, nil] as [Bool?] {
            var plist: [String: Any] = [
                "Label": "app.yuxino.fuwa",
                "ProgramArguments": [executable, LaunchAtLoginController.launchedAtLoginArgument],
            ]
            if let runAtLoad { plist["RunAtLoad"] = runAtLoad }
            let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
            try data.write(to: store.plistURL)
            #expect(!store.isInstalled)
        }

        let enabled: [String: Any] = [
            "Label": "app.yuxino.fuwa",
            "ProgramArguments": [executable, LaunchAtLoginController.launchedAtLoginArgument],
            "RunAtLoad": true,
        ]
        let enabledData = try PropertyListSerialization.data(fromPropertyList: enabled, format: .xml, options: 0)
        try enabledData.write(to: store.plistURL)
        #expect(store.isInstalled)
    }

    private struct Sandbox {
        let root: URL
        let applicationsDirectory: URL
        let launchAgentsDirectory: URL
        let appBundleURL: URL
        let executableURL: URL
    }

    private func makeSandbox(
        placeInApplications: Bool = true,
        customParentName: String = "Downloads"
    ) throws -> Sandbox {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent("fuwa-login-tests-\(UUID().uuidString)", isDirectory: true)
        let applicationsDirectory = root.appendingPathComponent("Applications", isDirectory: true)
        let launchAgentsDirectory = root.appendingPathComponent("LaunchAgents", isDirectory: true)
        let parentDirectory = placeInApplications
            ? applicationsDirectory
            : root.appendingPathComponent(customParentName, isDirectory: true)
        let appBundleURL = parentDirectory.appendingPathComponent("Fuwa.app", isDirectory: true)
        let macOSDir = appBundleURL.appendingPathComponent("Contents/MacOS", isDirectory: true)
        let executableURL = macOSDir.appendingPathComponent("Fuwa", isDirectory: false)

        try fm.createDirectory(at: applicationsDirectory, withIntermediateDirectories: true)
        try fm.createDirectory(at: macOSDir, withIntermediateDirectories: true)
        try Data("#!/bin/sh\nexit 0\n".utf8).write(to: executableURL)
        try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: executableURL.path)

        return Sandbox(
            root: root,
            applicationsDirectory: applicationsDirectory,
            launchAgentsDirectory: launchAgentsDirectory,
            appBundleURL: appBundleURL,
            executableURL: executableURL
        )
    }
}
