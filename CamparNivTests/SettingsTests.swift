import Foundation
import Testing
@testable import CamparNiv

@Suite("Dimensions enregistrées et avertissement")
struct SettingsTests {
    let store = TestDefaults()

    @Test("Les clés d'origine sont conservées")
    func originalKeys() {
        #expect(SettingsKeys.wheelbase == "CamparNiv.empattement")
        #expect(SettingsKeys.track == "CamparNiv.voie")
        #expect(SettingsKeys.pitchOffset == "CamparNiv.pitchOffset")
        #expect(SettingsKeys.rollOffset == "CamparNiv.rollOffset")
        #expect(DefaultDimensions.wheelbase == 4.00)
        #expect(DefaultDimensions.track == 1.80)
    }

    @Test("Une dimension enregistrée est relue et modifie le calcul")
    func storedDimensionsChangeResult() {
        let defaults = store.defaults
        let before = LevelingCalculator.heights(
            pitch: 1, roll: 1,
            wheelbase: DefaultDimensions.wheelbase, track: DefaultDimensions.track
        )

        defaults.set(5.0, forKey: SettingsKeys.wheelbase)
        defaults.set(2.0, forKey: SettingsKeys.track)
        let wheelbase = defaults.double(forKey: SettingsKeys.wheelbase)
        let track = defaults.double(forKey: SettingsKeys.track)
        #expect(wheelbase == 5.0)
        #expect(track == 2.0)

        let after = LevelingCalculator.heights(
            pitch: 1, roll: 1, wheelbase: wheelbase, track: track
        )
        #expect(after != before)
        #expect(abs(after.rearLeft - 8.73) < 0.01)
    }

    @Test("L'avertissement s'affiche tant qu'il n'est pas accepté, puis plus jamais")
    func disclaimerLifecycle() {
        let state = DisclaimerState(defaults: store.defaults)
        #expect(state.needsDisplay)
        #expect(!state.isAccepted)

        state.accept()
        #expect(state.isAccepted)
        #expect(!state.needsDisplay)

        let reloaded = DisclaimerState(defaults: store.defaults)
        #expect(!reloaded.needsDisplay)
    }
}
