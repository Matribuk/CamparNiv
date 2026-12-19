import Foundation
import Combine

// MARK: - Capteurs de mouvement

/// Filtre les angles du capteur, applique les décalages de calibration et
/// publie les inclinaisons affichées.
@MainActor
final class MotionManager: ObservableObject {
    @Published private(set) var pitch: Double = 0
    @Published private(set) var roll: Double = 0

    /// Faux si l'appareil ne fournit pas de mesures de mouvement.
    let isAvailable: Bool

    private let provider: MotionProviding
    private let defaults: UserDefaults
    private let seedsFilterWithFirstSample: Bool

    private var filteredPitch = 0.0
    private var filteredRoll = 0.0
    private var hasSample = false

    private var pitchOffset: Double
    private var rollOffset: Double

    private let filter = Leveling.filterCoefficient
    private var timer: Timer?

    /// - Parameters:
    ///   - provider: source des angles bruts.
    ///   - defaults: stockage des décalages de calibration.
    ///   - seedsFilterWithFirstSample: si vrai (mode démo uniquement), le
    ///     filtre part de la première mesure au lieu de 0, pour afficher
    ///     immédiatement la valeur de démonstration.
    ///   - startsImmediately: démarre les mesures dès la création, comme le
    ///     code d'origine.
    init(
        provider: MotionProviding,
        defaults: UserDefaults = .standard,
        seedsFilterWithFirstSample: Bool = false,
        startsImmediately: Bool = true
    ) {
        self.provider = provider
        self.defaults = defaults
        self.seedsFilterWithFirstSample = seedsFilterWithFirstSample
        self.isAvailable = provider.isAvailable
        self.pitchOffset = defaults.double(forKey: SettingsKeys.pitchOffset)
        self.rollOffset = defaults.double(forKey: SettingsKeys.rollOffset)

        if startsImmediately {
            start()
        }
    }

    /// Vrai tant que les mesures et le minuteur tournent.
    var isRunning: Bool { timer != nil }

    /// Démarre les mesures et le minuteur (sans effet si déjà démarré ou si
    /// le capteur est indisponible).
    func start() {
        guard isAvailable, timer == nil else { return }

        provider.start()

        timer = Timer.scheduledTimer(
            withTimeInterval: Leveling.updateInterval,
            repeats: true
        ) { [weak self] _ in
            // Le minuteur tourne sur la boucle principale.
            MainActor.assumeIsolated {
                self?.tick()
            }
        }
    }

    /// Arrête les mesures et le minuteur.
    func stop() {
        timer?.invalidate()
        timer = nil
        provider.stop()
    }

    /// Une itération du filtre : lit la mesure brute et met à jour
    /// les inclinaisons publiées.
    func tick() {
        guard let angles = provider.currentAngles() else { return }

        if seedsFilterWithFirstSample && !hasSample {
            filteredPitch = angles.pitch
            filteredRoll = angles.roll
        } else {
            filteredPitch += filter * (angles.pitch - filteredPitch)
            filteredRoll += filter * (angles.roll - filteredRoll)
        }
        hasSample = true

        pitch = filteredPitch - pitchOffset
        roll = filteredRoll - rollOffset
    }

    /// Prend la position actuelle comme référence (inclinaisons à zéro) et
    /// l'enregistre.
    func calibrate() {
        pitchOffset = filteredPitch
        rollOffset = filteredRoll

        defaults.set(pitchOffset, forKey: SettingsKeys.pitchOffset)
        defaults.set(rollOffset, forKey: SettingsKeys.rollOffset)

        pitch = 0
        roll = 0
    }

    isolated deinit {
        timer?.invalidate()
        provider.stop()
    }
}
