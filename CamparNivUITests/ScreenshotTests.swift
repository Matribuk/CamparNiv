import XCTest

/// Génère les cinq scènes de la fiche App Store (lane `screenshots`).
/// La langue et l'appareil sont fixés par fastlane snapshot (Snapfile).
final class ScreenshotTests: CamparNivUITestCase {

    @MainActor
    private func launchForScreenshot(pitch: Double, roll: Double, extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        setupSnapshot(app)
        app.launchArguments += [
            "-demoMode", "1",
            "-demoPitch", String(pitch),
            "-demoRoll", String(roll),
            "-demoAcceptDisclaimer", "1",
        ] + extra
        app.launch()
        XCTAssertTrue(element(app, "statusBanner").waitForExistence(timeout: 15))
        return app
    }

    /// 01 — Écran principal, véhicule penché : quatre hauteurs différentes.
    @MainActor
    func test01Calage() {
        _ = launchForScreenshot(pitch: 1.8, roll: -0.9)
        snapshot("01_Calage")
    }

    /// 02 — Écran principal à plat : bandeau vert, quatre roues à 0,0.
    @MainActor
    func test02Horizontal() {
        _ = launchForScreenshot(pitch: 0, roll: 0)
        snapshot("02_Horizontal")
    }

    /// 03 — Écran des dimensions avec des valeurs réalistes (380 cm / 205 cm).
    @MainActor
    func test03Dimensions() {
        let app = launchForScreenshot(
            pitch: 1.8, roll: -0.9,
            extra: ["-demoWheelbaseCm", "380", "-demoTrackCm", "205"]
        )
        element(app, "dimensionsButton").tap()
        XCTAssertTrue(element(app, "wheelbaseField").waitForExistence(timeout: 10))
        snapshot("03_Dimensions")
    }

    /// 04 — Écran de calibration, valeurs non nulles avant appui.
    @MainActor
    func test04Calibration() {
        let app = launchForScreenshot(pitch: 0.6, roll: 0.3)
        element(app, "calibrationButton").tap()
        XCTAssertTrue(element(app, "calibrateButton").waitForExistence(timeout: 10))
        snapshot("04_Calibration")
    }

    /// 05 — Écran principal en mode sombre, autre inclinaison.
    @MainActor
    func test05Sombre() {
        _ = launchForScreenshot(pitch: -1.2, roll: 1.5, extra: ["-demoColorScheme", "dark"])
        snapshot("05_Sombre")
    }
}
