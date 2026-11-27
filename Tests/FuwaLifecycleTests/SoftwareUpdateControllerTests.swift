import Foundation
import FuwaCore
import Sparkle
import Testing
@testable import Fuwa

@Suite(.serialized)
@MainActor
struct SoftwareUpdateControllerTests {
    @Test func currentVersionReasonsConfirmUpToDate() async {
        for reason in [SPUNoUpdateFoundReason.onLatestVersion, .onNewerThanLatestVersion] {
            let model = AppModel()
            let driver = FuwaUpdateUserDriver(model: model)
            await driver.showUpdateNotFoundWithError(noUpdateError(reason))
            #expect(model.softwareUpdate.phase == .current)
            #expect(model.softwareUpdate.errorMessage == nil)
        }
    }

    @Test func incompatibleUpdateDoesNotReportUpToDate() async {
        for reason in [SPUNoUpdateFoundReason.systemIsTooOld, .systemIsTooNew,
                       .hardwareDoesNotSupportARM64] {
            let model = AppModel()
            let driver = FuwaUpdateUserDriver(model: model)
            let suggestion = "This update requires a supported macOS version or Mac."
            await driver.showUpdateNotFoundWithError(noUpdateError(reason, suggestion: suggestion))
            #expect(model.softwareUpdate.phase == .failed)
            #expect(model.softwareUpdate.errorMessage == suggestion)
            #expect(model.softwareUpdate.canRetry)
        }
    }

    @Test func missingOrUnknownReasonDoesNotConfirmCurrentVersion() async {
        let model = AppModel()
        let driver = FuwaUpdateUserDriver(model: model)
        for error in [noUpdateError(.unknown), NSError(domain: "SUSparkleErrorDomain", code: 1001)] {
            await driver.showUpdateNotFoundWithError(error)
            #expect(model.softwareUpdate.phase == .failed)
            #expect(model.softwareUpdate.errorMessage == model.copy.text(.updateFailedMessage))
        }
    }

    @Test func cancelledDownloadIgnoresLateDownloadProgress() {
        let model = AppModel()
        let driver = FuwaUpdateUserDriver(model: model)
        driver.showDownloadInitiated(cancellation: {})
        driver.cancelCurrentOperation()
        #expect(model.softwareUpdate.phase == .cancelled)

        driver.showDownloadDidReceiveExpectedContentLength(1_024)
        driver.showDownloadDidReceiveData(ofLength: 512)

        #expect(model.softwareUpdate.phase == .cancelled)
        #expect(model.softwareUpdate.expectedBytes == nil)
        #expect(model.softwareUpdate.receivedBytes == 0)
        #expect(model.softwareUpdate.canRetry)
    }

    @Test func cancelledDownloadIgnoresLateExtractionProgress() async {
        let model = AppModel()
        let driver = FuwaUpdateUserDriver(model: model)
        driver.showDownloadInitiated(cancellation: {})
        driver.cancelCurrentOperation()

        driver.showDownloadDidStartExtractingUpdate()
        driver.showExtractionReceivedProgress(0.5)
        var receivedChoice: SPUUserUpdateChoice?
        let choiceTask = Task<SPUUserUpdateChoice, Never> { @MainActor in
            let choice = await driver.showReadyToInstallAndRelaunch()
            receivedChoice = choice
            return choice
        }
        for _ in 0..<100 where receivedChoice == nil {
            try? await Task.sleep(for: .milliseconds(10))
        }
        #expect(model.softwareUpdate.phase == .cancelled)
        driver.chooseInstall()
        #expect(await choiceTask.value == .dismiss)
        #expect(receivedChoice == .dismiss)
        #expect(model.softwareUpdate.phase == .cancelled)
        #expect(model.softwareUpdate.extractionProgress == nil)
        #expect(model.softwareUpdate.canRetry)
    }

    @Test func activeDownloadPublishesProgressAndAcceptsInstallation() async {
        let model = AppModel()
        let driver = FuwaUpdateUserDriver(model: model)
        driver.showDownloadInitiated(cancellation: {})
        driver.showDownloadDidReceiveExpectedContentLength(1_024)
        driver.showDownloadDidReceiveData(ofLength: 512)
        #expect(model.softwareUpdate.phase == .downloading)
        #expect(model.softwareUpdate.downloadProgress == 0.5)

        driver.showDownloadDidStartExtractingUpdate()
        driver.showExtractionReceivedProgress(0.25)
        #expect(model.softwareUpdate.phase == .extracting)
        #expect(model.softwareUpdate.normalizedExtractionProgress == 0.25)

        let choiceTask = Task { @MainActor in await driver.showReadyToInstallAndRelaunch() }
        for _ in 0..<100 where model.softwareUpdate.phase != .ready {
            try? await Task.sleep(for: .milliseconds(10))
        }
        #expect(model.softwareUpdate.phase == .ready)
        driver.chooseInstall()
        #expect(await choiceTask.value == .install)
    }

    private func noUpdateError(
        _ reason: SPUNoUpdateFoundReason,
        suggestion: String? = nil
    ) -> NSError {
        var userInfo: [String: Any] = [SPUNoUpdateFoundReasonKey: NSNumber(value: reason.rawValue)]
        if let suggestion {
            userInfo[NSLocalizedRecoverySuggestionErrorKey] = suggestion
        }
        return NSError(domain: "SUSparkleErrorDomain", code: 1001, userInfo: userInfo)
    }
}
