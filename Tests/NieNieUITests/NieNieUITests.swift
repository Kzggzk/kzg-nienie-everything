import Foundation
import XCTest

final class NieNieUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // MARK: - Launch, Wait & Screenshot Helpers

    @MainActor
    private func launchApp(arguments: [String]) async throws -> XCUIApplication {
        let app = XCUIApplication()
        var merged = ["--uitest-no-audio"]
        for arg in arguments where merged.contains(arg) == false {
            merged.append(arg)
        }
        app.launchArguments = merged
        app.launch()

        // Allow SceneKit 3D studio stage and SwiftUI HUD to render and settle cleanly.
        try await Task.sleep(nanoseconds: 650_000_000)
        return app
    }

    @MainActor
    private func element(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)[identifier].firstMatch
    }

    @MainActor
    private func waitForElement(
        _ identifier: String,
        in app: XCUIApplication,
        timeout: TimeInterval = 10.0,
        file: StaticString = #filePath,
        line: UInt = #line
    ) -> XCUIElement {
        let target = element(identifier, in: app)
        XCTAssertTrue(
            target.waitForExistence(timeout: timeout),
            "Expected above-the-fold UI element '\(identifier)' to appear within \(timeout)s",
            file: file,
            line: line
        )
        return target
    }

    @MainActor
    private func tapElement(
        _ identifier: String,
        in app: XCUIApplication,
        timeout: TimeInterval = 10.0,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async throws {
        let target = waitForElement(identifier, in: app, timeout: timeout, file: file, line: line)
        if target.isHittable {
            target.tap()
        } else {
            // Brief settle for SwiftUI glass toolbar transition before coordinate tap fallback.
            try await Task.sleep(nanoseconds: 250_000_000)
            if target.isHittable {
                target.tap()
            } else {
                target.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            }
        }
    }

    @MainActor
    private func waitForDisappearance(
        _ identifier: String,
        in app: XCUIApplication,
        timeout: TimeInterval = 5.0
    ) async throws {
        let target = element(identifier, in: app)
        let deadline = Date().addingTimeInterval(timeout)
        while target.exists && Date() < deadline {
            try await Task.sleep(nanoseconds: 100_000_000)
        }
        // Respect ViewModel 120ms post-dismiss sheet settle guard plus modal animation completion.
        try await Task.sleep(nanoseconds: 300_000_000)
    }

    @MainActor
    private func captureScreenshot(named name: String) async throws {
        // 0.6s settle window so SceneKit PBR frames, shards, and SwiftUI animations complete crisply.
        try await Task.sleep(nanoseconds: 600_000_000)
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    // MARK: - 1. Frozen Grape Pinch & Shatter (Dark · ZH)

    @MainActor
    func test01_FrozenGrapePinch_DarkZH() async throws {
        let app = try await launchApp(arguments: [
            "--uitest-specimen=frozen_grape",
            "--uitest-tool=pinchCrush",
            "--uitest-progress=mid",
            "--uitest-studio=midnightSlate",
            "--uitest-lang=zh",
            "--uitest-theme=dark",
            "--uitest-seed-history"
        ])

        _ = waitForElement("nienie.specimen.pill", in: app)
        _ = waitForElement("nienie.primary.action", in: app)
        try await captureScreenshot(named: "01_frozen_grape_pinch_dark_zh")

        try await tapElement("nienie.primary.action", in: app)
        try await captureScreenshot(named: "02_frozen_grape_shatter_dark_zh")
    }

    // MARK: - 2. Crystal Ice Cube Brass Tap (Dark · ZH)

    @MainActor
    func test02_CrystalIceBrassTap_DarkZH() async throws {
        let app = try await launchApp(arguments: [
            "--uitest-specimen=crystal_ice_cube",
            "--uitest-tool=brassSpoon",
            "--uitest-progress=mid",
            "--uitest-studio=midnightSlate",
            "--uitest-lang=zh",
            "--uitest-theme=dark"
        ])

        _ = waitForElement("nienie.specimen.pill", in: app)
        _ = waitForElement("nienie.primary.action", in: app)
        try await captureScreenshot(named: "03_crystal_ice_tap_dark_zh")
    }

    // MARK: - 3. Raw Honeycomb Damascus Slice on Kyoto Hinoki (Light · EN)

    @MainActor
    func test03_HoneycombKnifeSlice_HinokiLightEN() async throws {
        let app = try await launchApp(arguments: [
            "--uitest-specimen=raw_honeycomb",
            "--uitest-tool=hinokiKnife",
            "--uitest-progress=mid",
            "--uitest-studio=kyotoHinoki",
            "--uitest-lang=en",
            "--uitest-theme=light",
            "--uitest-seed-history"
        ])

        _ = waitForElement("nienie.specimen.pill", in: app)
        _ = waitForElement("nienie.primary.action", in: app)
        try await captureScreenshot(named: "04_honeycomb_slice_hinoki_light_en")
    }

    // MARK: - 4. Lavender Soap Carving (Marble · Light · ZH) & Bubble Wrap Pop (Velvet · Dark · EN)

    @MainActor
    func test04_LavenderSoapCarveAndBubblePop() async throws {
        let soapApp = try await launchApp(arguments: [
            "--uitest-specimen=lavender_artisan_soap",
            "--uitest-tool=carvingBlade",
            "--uitest-progress=mid",
            "--uitest-studio=patisserieMarble",
            "--uitest-lang=zh",
            "--uitest-theme=light",
            "--uitest-unlock-all"
        ])

        _ = waitForElement("nienie.specimen.pill", in: soapApp)
        _ = waitForElement("nienie.primary.action", in: soapApp)
        try await captureScreenshot(named: "05_lavender_soap_carve_marble_zh")
        soapApp.terminate()

        let bubbleApp = try await launchApp(arguments: [
            "--uitest-specimen=tactile_bubble_wrap",
            "--uitest-tool=burstPop",
            "--uitest-progress=mid",
            "--uitest-studio=velvetBooth",
            "--uitest-lang=en",
            "--uitest-theme=dark"
        ])

        _ = waitForElement("nienie.specimen.pill", in: bubbleApp)
        _ = waitForElement("nienie.primary.action", in: bubbleApp)
        try await captureScreenshot(named: "06_bubble_wrap_velvet_dark_en")
    }

    // MARK: - 5. 34-Specimen Vault & $0.99/$4.99 Pro Paywall (Dark · ZH)

    @MainActor
    func test05_VaultAndPaywall_34Specimens() async throws {
        let vaultApp = try await launchApp(arguments: [
            "--uitest-specimen=frozen_grape",
            "--uitest-lang=zh",
            "--uitest-theme=dark",
            "--uitest-seed-history"
        ])

        try await tapElement("nienie.specimen.pill", in: vaultApp)
        _ = waitForElement("sheet.vault.root", in: vaultApp)
        try await captureScreenshot(named: "07_specimen_vault_34_zh")

        try await tapElement("sheet.close.button", in: vaultApp)
        try await waitForDisappearance("sheet.vault.root", in: vaultApp)
        vaultApp.terminate()

        let paywallApp = try await launchApp(arguments: [
            "--uitest-sheet=paywall",
            "--uitest-specimen=lavender_artisan_soap",
            "--uitest-lang=zh",
            "--uitest-theme=dark"
        ])

        _ = waitForElement("sheet.paywall.root", in: paywallApp)
        try await captureScreenshot(named: "08_pro_paywall_099_zh")
    }

    // MARK: - 6. Studio Picker, History Jar & Binaural Settings (Dark · ZH)

    @MainActor
    func test06_StudioJarAndBinauralSettings() async throws {
        let app = try await launchApp(arguments: [
            "--uitest-lang=zh",
            "--uitest-theme=dark",
            "--uitest-seed-history"
        ])

        try await tapElement("nienie.studio.pill", in: app)
        _ = waitForElement("sheet.studio.root", in: app)
        try await captureScreenshot(named: "09_studio_picker_zh")
        try await tapElement("sheet.close.button", in: app)
        try await waitForDisappearance("sheet.studio.root", in: app)

        try await tapElement("nienie.jar.pill", in: app)
        _ = waitForElement("sheet.jar.root", in: app)
        try await captureScreenshot(named: "10_history_jar_zh")
        try await tapElement("sheet.close.button", in: app)
        try await waitForDisappearance("sheet.jar.root", in: app)

        try await tapElement("nienie.settings.pill", in: app)
        _ = waitForElement("sheet.settings.root", in: app)
        try await captureScreenshot(named: "11_binaural_settings_zh")
        try await tapElement("sheet.close.button", in: app)
        try await waitForDisappearance("sheet.settings.root", in: app)
    }

    // MARK: - 7. Crush Summary, 1080x1350 Monograph Card & Achievements

    @MainActor
    func test07_SummaryExportCardAndAchievements() async throws {
        let summaryApp = try await launchApp(arguments: [
            "--uitest-sheet=summary",
            "--uitest-lang=zh",
            "--uitest-theme=dark",
            "--uitest-seed-history"
        ])

        _ = waitForElement("sheet.summary.root", in: summaryApp)
        try await captureScreenshot(named: "12_crush_summary_dark_zh")
        summaryApp.terminate()

        let exportApp = try await launchApp(arguments: [
            "--uitest-sheet=export",
            "--uitest-lang=zh",
            "--uitest-theme=light",
            "--uitest-seed-history"
        ])

        _ = waitForElement("sheet.export.root", in: exportApp)
        try await captureScreenshot(named: "13_export_monograph_card")
        exportApp.terminate()

        let achievementsApp = try await launchApp(arguments: [
            "--uitest-sheet=achievements",
            "--uitest-lang=en",
            "--uitest-theme=dark",
            "--uitest-seed-history"
        ])

        _ = waitForElement("sheet.achievements.root", in: achievementsApp)
        try await captureScreenshot(named: "14_achievements_en")
    }

    // MARK: - 8. Oasis Dry Floral Foam Walnut Roller & 22 Pro Vault Grid (Dark · ZH)

    @MainActor
    func test08_FloralFoamRollerAndProVaultGrid() async throws {
        let foamApp = try await launchApp(arguments: [
            "--uitest-specimen=floral_dry_foam",
            "--uitest-tool=walnutRoller",
            "--uitest-progress=mid",
            "--uitest-studio=midnightSlate",
            "--uitest-lang=zh",
            "--uitest-theme=dark",
            "--uitest-unlock-all"
        ])

        _ = waitForElement("nienie.specimen.pill", in: foamApp)
        _ = waitForElement("nienie.primary.action", in: foamApp)
        try await captureScreenshot(named: "15_floral_foam_roller_dark_zh")
        foamApp.terminate()

        let proVaultApp = try await launchApp(arguments: [
            "--uitest-sheet=vault",
            "--uitest-vault-filter=pro",
            "--uitest-lang=zh",
            "--uitest-theme=dark",
            "--uitest-seed-history"
        ])

        _ = waitForElement("sheet.vault.root", in: proVaultApp)
        _ = waitForElement("vault.playlists.strip", in: proVaultApp)
        try await captureScreenshot(named: "16_vault_pro_22_grid_zh")
    }
}
