import Foundation
import Testing
@testable import CamparNiv

/// UserDefaults isolé pour un test, nettoyé à la fin.
final class TestDefaults {
    let suiteName = "CamparNivTests.\(UUID().uuidString)"
    let defaults: UserDefaults

    init() {
        defaults = UserDefaults(suiteName: suiteName)!
    }

    deinit {
        defaults.removePersistentDomain(forName: suiteName)
    }
}

@MainActor
@Suite("MotionManager et DemoMotionProvider")
struct MotionManagerTests {
    let store = TestDefaults()

    private func makeManager(
        _ provider: DemoMotionProvider,
        seeds: Bool = false
    ) -> MotionManager {
        MotionManager(
            provider: provider,
            defaults: store.defaults,
            seedsFilterWithFirstSample: seeds,
            startsImmediately: false
        )
    }

    @Test("Le filtre suit la récurrence f += 0,15·(x−f)")
    func filterFollowsRecurrence() {
        let provider = DemoMotionProvider(pitch: 4, roll: -2)
        let manager = makeManager(provider)
        var pitch = 0.0
        var roll = 0.0
        for _ in 0..<10 {
            manager.tick()
            pitch += Leveling.filterCoefficient * (4 - pitch)
            roll += Leveling.filterCoefficient * (-2 - roll)
            #expect(abs(manager.pitch - pitch) < 1e-12)
            #expect(abs(manager.roll - roll) < 1e-12)
        }
    }

    @Test("Le filtre converge vers la valeur fournie")
    func filterConverges() {
        let provider = DemoMotionProvider(pitch: 3, roll: -1.5)
        let manager = makeManager(provider)
        for _ in 0..<100 { manager.tick() }
        #expect(abs(manager.pitch - 3) < 1e-3)
        #expect(abs(manager.roll + 1.5) < 1e-3)
    }

    @Test("Sans amorçage, le premier tick n'affiche qu'une fraction")
    func noSeedStartsFromZero() {
        let manager = makeManager(DemoMotionProvider(pitch: 2, roll: 0))
        manager.tick()
        #expect(abs(manager.pitch - 0.3) < 1e-12)
    }

    @Test("seedsFilterWithFirstSample affiche la valeur dès le premier tick")
    func seededFirstTick() {
        let manager = makeManager(DemoMotionProvider(pitch: 2, roll: -1), seeds: true)
        manager.tick()
        #expect(manager.pitch == 2)
        #expect(manager.roll == -1)
    }

    @Test("calibrate() ramène à 0, enregistre les décalages et une nouvelle instance les relit")
    func calibrationPersists() {
        let provider = DemoMotionProvider(pitch: 5, roll: 3)
        let manager = makeManager(provider, seeds: true)
        manager.tick()
        manager.calibrate()
        #expect(manager.pitch == 0)
        #expect(manager.roll == 0)
        #expect(store.defaults.double(forKey: SettingsKeys.pitchOffset) == 5)
        #expect(store.defaults.double(forKey: SettingsKeys.rollOffset) == 3)

        // Nouvelle instance : valeur affichée = brut − décalage.
        provider.pitch = 8
        provider.roll = 1
        let reloaded = makeManager(provider, seeds: true)
        reloaded.tick()
        #expect(reloaded.pitch == 3)
        #expect(reloaded.roll == -2)
    }

    @Test("Capteur indisponible : rien ne démarre")
    func unavailableSensor() {
        let provider = DemoMotionProvider(pitch: 5, roll: 5, isAvailable: false)
        let manager = MotionManager(
            provider: provider, defaults: store.defaults, startsImmediately: false
        )
        #expect(!manager.isAvailable)
        manager.start()
        #expect(!manager.isRunning)
        #expect(!provider.isRunning)
        manager.tick()
        #expect(manager.pitch == 0)
        #expect(manager.roll == 0)
    }

    @Test("start() et stop() pilotent le minuteur et le fournisseur")
    func startStop() {
        let provider = DemoMotionProvider()
        let manager = makeManager(provider)
        #expect(!manager.isRunning)
        #expect(!provider.isRunning)

        manager.start()
        #expect(manager.isRunning)
        #expect(provider.isRunning)

        manager.stop()
        #expect(!manager.isRunning)
        #expect(!provider.isRunning)

        manager.start()
        #expect(manager.isRunning)
        #expect(provider.isRunning)
        manager.stop()
    }
}
