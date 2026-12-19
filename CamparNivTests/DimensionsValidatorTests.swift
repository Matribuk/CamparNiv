import Foundation
import Testing
@testable import CamparNiv

@Suite("Validation des dimensions")
struct DimensionsValidatorTests {
    let fr = Locale(identifier: "fr_FR")
    let us = Locale(identifier: "en_US")

    private func validate(_ wheelbase: String, _ track: String, _ locale: Locale? = nil)
        -> Result<VehicleDimensions, DimensionsValidationError> {
        DimensionsValidator.validate(
            wheelbaseCm: wheelbase, trackCm: track, locale: locale ?? fr
        )
    }

    @Test("Saisies invalides", arguments: [
        "", "   ", "0", "0,0", "-400", "-1", "abc", "4m", "inf", "nan", "NaN", "Infinity",
        "1,2,3", "1.2.3", "1,2.3", "3 80", ",", ".", "1e3", "+400",
    ])
    func invalidValues(_ text: String) {
        #expect(validate(text, "180") == .failure(.invalidValue))
        #expect(validate("400", text) == .failure(.invalidValue))
    }

    @Test("Virgule décimale en fr_FR et en en_US", arguments: [
        ("380,5", 380.5), ("380.5", 380.5), ("  380,5  ", 380.5), ("400", 400), ("400,", 400),
    ])
    func decimalSeparators(_ input: (String, Double)) {
        #expect(DimensionsValidator.parse(input.0, locale: fr) == input.1)
        #expect(DimensionsValidator.parse(input.0, locale: us) == input.1)
    }

    @Test("Conversion cm vers m")
    func conversion() throws {
        let dims = try validate("380,5", "180.5").get()
        #expect(abs(dims.wheelbase - 3.805) < 1e-9)
        #expect(abs(dims.track - 1.805) < 1e-9)
    }

    @Test("Bornes incluses", arguments: [
        ("150", "100"), ("800", "300"), ("150", "300"), ("800", "100"),
    ])
    func boundsAccepted(_ input: (String, String)) throws {
        let dims = try validate(input.0, input.1).get()
        #expect(abs(dims.wheelbase - Double(input.0)! / 100) < 1e-9)
        #expect(abs(dims.track - Double(input.1)! / 100) < 1e-9)
    }

    @Test("Empattement hors bornes", arguments: ["149,9", "800,1", "10", "5000"])
    func wheelbaseOutOfRange(_ text: String) {
        #expect(validate(text, "180") == .failure(.wheelbaseOutOfRange))
    }

    @Test("Voie hors bornes", arguments: ["99,9", "300,1", "10", "5000"])
    func trackOutOfRange(_ text: String) {
        #expect(validate("400", text) == .failure(.trackOutOfRange))
    }

    @Test("Valeur invalide prioritaire sur le hors-bornes")
    func invalidBeatsRange() {
        #expect(validate("10", "abc") == .failure(.invalidValue))
    }
}
