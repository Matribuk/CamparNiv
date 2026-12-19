import XCTest

/// Langue d'exécution d'un parcours d'interface.
struct UITestLanguage {
    let code: String
    let locale: String
    let decimal: String
    let level: String
    let adjust: String
    let saved: String
    let wheelbaseOutOfRange: String

    static let french = UITestLanguage(
        code: "fr", locale: "fr_FR", decimal: ",",
        level: "HORIZONTAL", adjust: "AJUSTER LES CALES",
        saved: "Dimensions enregistrées.",
        wheelbaseOutOfRange: "L’empattement doit être compris entre 150 et 800 cm."
    )

    static let english = UITestLanguage(
        code: "en", locale: "en_US", decimal: ".",
        level: "LEVEL", adjust: "ADJUST THE BLOCKS",
        saved: "Dimensions saved.",
        wheelbaseOutOfRange: "The wheelbase must be between 150 and 800 cm."
    )

    static let all = [french, english]

    /// Formate un nombre avec le séparateur décimal de la langue.
    func number(_ text: String) -> String {
        text.replacingOccurrences(of: ".", with: decimal)
    }
}

/// Outils communs aux tests d'interface (mode démo, sans capteur réel).
class CamparNivUITestCase: XCTestCase {

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    /// Lance l'app en mode démo dans la langue donnée.
    @MainActor
    func launch(
        _ language: UITestLanguage,
        pitch: Double,
        roll: Double,
        acceptDisclaimer: Bool = true,
        extra: [String] = []
    ) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-demoMode", "1",
            "-demoPitch", String(pitch),
            "-demoRoll", String(roll),
            "-AppleLanguages", "(\(language.code))",
            "-AppleLocale", language.locale,
        ] + (acceptDisclaimer ? ["-demoAcceptDisclaimer", "1"] : []) + extra
        app.launch()
        return app
    }

    @MainActor
    func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any)[identifier].firstMatch
    }

    /// Attend qu'un élément existe et que son libellé contienne `text`.
    @MainActor
    func assertLabel(
        _ element: XCUIElement,
        contains text: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertTrue(element.waitForExistence(timeout: 10), "Élément absent : \(element)", file: file, line: line)
        let predicate = NSPredicate(format: "label CONTAINS %@", text)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        let result = XCTWaiter().wait(for: [expectation], timeout: 5)
        XCTAssertEqual(result, .completed, "« \(element.label) » ne contient pas « \(text) »", file: file, line: line)
    }

    /// Remplace le contenu d'un champ texte.
    ///
    /// Selon l'appareil, l'appui place le curseur au début ou à la fin du
    /// texte (aligné à droite) : le nombre est donc sélectionné par un double
    /// appui, puis remplacé par la saisie. Repli : effacement à la fin.
    @MainActor
    func replaceText(in field: XCUIElement, with text: String) {
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.doubleTap()
        field.typeText(text)
        if (field.value as? String) != text {
            let current = (field.value as? String) ?? ""
            field.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
            field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count + 2))
            field.typeText(text)
        }
        XCTAssertEqual(field.value as? String, text, "Saisie non prise en compte")
    }

    /// Revient à l'écran précédent de la pile de navigation.
    @MainActor
    func goBack(_ app: XCUIApplication) {
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }
}
