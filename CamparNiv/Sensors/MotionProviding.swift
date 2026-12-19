import Foundation
import CoreMotion

/// Source d'angles bruts (tangage, roulis) en degrés.
///
/// Permet de remplacer le capteur réel par des valeurs fixes : le simulateur
/// n'a pas de capteur de mouvement, et les tests doivent être déterministes.
@MainActor
protocol MotionProviding: AnyObject {
    /// Vrai si l'appareil fournit des mesures de mouvement.
    var isAvailable: Bool { get }
    /// Démarre les mesures.
    func start()
    /// Arrête les mesures.
    func stop()
    /// Dernière mesure brute en degrés, ou `nil` si aucune n'est encore disponible.
    func currentAngles() -> (pitch: Double, roll: Double)?
}

/// Capteur réel (CoreMotion), réglé comme dans le code d'origine.
@MainActor
final class CoreMotionProvider: MotionProviding {
    private let manager = CMMotionManager()

    init() {
        manager.deviceMotionUpdateInterval = Leveling.updateInterval
    }

    var isAvailable: Bool { manager.isDeviceMotionAvailable }

    func start() {
        guard isAvailable, !manager.isDeviceMotionActive else { return }
        manager.startDeviceMotionUpdates(using: .xArbitraryZVertical)
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
    }

    func currentAngles() -> (pitch: Double, roll: Double)? {
        guard let data = manager.deviceMotion else { return nil }
        return (
            pitch: data.attitude.pitch * 180 / .pi,
            roll: data.attitude.roll * 180 / .pi
        )
    }
}

/// Fournisseur de démonstration : renvoie des angles fixes, modifiables
/// (scénario). Utilisé par le mode démo, les tests et les captures.
@MainActor
final class DemoMotionProvider: MotionProviding {
    var pitch: Double
    var roll: Double
    var isAvailable: Bool
    private(set) var isRunning = false

    init(pitch: Double = 0, roll: Double = 0, isAvailable: Bool = true) {
        self.pitch = pitch
        self.roll = roll
        self.isAvailable = isAvailable
    }

    func start() { isRunning = isAvailable }
    func stop() { isRunning = false }

    func currentAngles() -> (pitch: Double, roll: Double)? {
        isAvailable ? (pitch: pitch, roll: roll) : nil
    }
}
