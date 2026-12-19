import XCTest

/// Parcours d'interface en mode démo, en français puis en anglais.
/// Lancés par `make uitest` sur un iPhone puis un iPad.
final class CamparNivUITests: CamparNivUITestCase {

    /// Premier lancement → avertissement → acceptation → écran principal
    /// avec les quatre roues et les valeurs attendues pour 1,8° / −0,9°.
    @MainActor
    func testPremierLancementPuisEcranPrincipal() {
        for language in UITestLanguage.all {
            let app = launch(language, pitch: 1.8, roll: -0.9, acceptDisclaimer: false)

            let accept = element(app, "disclaimerAcceptButton")
            XCTAssertTrue(accept.waitForExistence(timeout: 10), "Avertissement non affiché (\(language.code))")
            XCTAssertFalse(element(app, "statusBanner").exists, "Écran principal visible avant l'acceptation")
            accept.tap()

            assertLabel(element(app, "statusBanner"), contains: language.adjust)
            assertLabel(element(app, "wheel.frontLeft"), contains: language.number("2.8"))
            assertLabel(element(app, "wheel.frontRight"), contains: language.number("0.0"))
            assertLabel(element(app, "wheel.rearLeft"), contains: language.number("15.4"))
            assertLabel(element(app, "wheel.rearRight"), contains: language.number("12.6"))
            assertLabel(element(app, "pitchLabel"), contains: language.number("1.80"))
            assertLabel(element(app, "rollLabel"), contains: language.number("-0.90"))
            XCTAssertTrue(element(app, "reminderText").exists, "Rappel permanent absent")

            app.terminate()
        }
    }

    /// Dimensions : saisie, enregistrement, valeurs mises à jour ;
    /// saisie invalide → message.
    @MainActor
    func testDimensions() {
        for language in UITestLanguage.all {
            let app = launch(language, pitch: 1.8, roll: -0.9)

            element(app, "dimensionsButton").tap()

            // Saisie hors bornes → message d'erreur.
            replaceText(in: element(app, "wheelbaseField"), with: "50")
            element(app, "saveDimensionsButton").tap()
            assertLabel(element(app, "dimensionsMessage"), contains: language.wheelbaseOutOfRange)

            // Saisie valide, avec le séparateur décimal de la langue.
            replaceText(in: element(app, "wheelbaseField"), with: language.number("380.0"))
            replaceText(in: element(app, "trackField"), with: "205")
            element(app, "saveDimensionsButton").tap()
            assertLabel(element(app, "dimensionsMessage"), contains: language.saved)

            goBack(app)

            // 3,80 m / 2,05 m à 1,8° / −0,9° : 3,2 / 0,0 / 15,2 / 11,9 cm.
            assertLabel(element(app, "wheel.frontLeft"), contains: language.number("3.2"))
            assertLabel(element(app, "wheel.frontRight"), contains: language.number("0.0"))
            assertLabel(element(app, "wheel.rearLeft"), contains: language.number("15.2"))
            assertLabel(element(app, "wheel.rearRight"), contains: language.number("11.9"))
            app.terminate()
        }
    }

    /// Calibration : appui sur « Calibrer » → inclinaisons à 0,00° et état
    /// « Horizontal ».
    @MainActor
    func testCalibration() {
        for language in UITestLanguage.all {
            let app = launch(language, pitch: 0.6, roll: 0.3)

            assertLabel(element(app, "statusBanner"), contains: language.adjust)
            element(app, "calibrationButton").tap()

            assertLabel(element(app, "calibrationPitchLabel"), contains: language.number("0.60"))
            element(app, "calibrateButton").tap()
            assertLabel(element(app, "calibrationPitchLabel"), contains: language.number("0.00"))
            assertLabel(element(app, "calibrationRollLabel"), contains: language.number("0.00"))

            goBack(app)
            assertLabel(element(app, "statusBanner"), contains: language.level)
            assertLabel(element(app, "wheel.rearRight"), contains: language.number("0.0"))
            app.terminate()
        }
    }
}
