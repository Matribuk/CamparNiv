import Foundation
import CoreMotion
import Combine

// MARK: - Capteurs de mouvement
@MainActor
final class MotionManager: ObservableObject {
    private let manager = CMMotionManager()

    @Published var pitch: Double = 0
    @Published var roll: Double = 0

    private var filteredPitch = 0.0
    private var filteredRoll = 0.0

    private var pitchOffset = UserDefaults.standard.double(forKey: SettingsKeys.pitchOffset)
    private var rollOffset = UserDefaults.standard.double(forKey: SettingsKeys.rollOffset)

    private let filter = Leveling.filterCoefficient

    init() {
        manager.deviceMotionUpdateInterval = Leveling.updateInterval

        guard manager.isDeviceMotionAvailable else {
            return
        }

        manager.startDeviceMotionUpdates(
            using: .xArbitraryZVertical
        )

        Timer.scheduledTimer(
            withTimeInterval: Leveling.updateInterval,
            repeats: true
        ) { [weak self] _ in
            // Le minuteur tourne sur la boucle principale.
            MainActor.assumeIsolated {
            guard let self else { return }
            guard let data = self.manager.deviceMotion else { return }

            let newPitch = data.attitude.pitch * 180 / .pi
            let newRoll = data.attitude.roll * 180 / .pi

            self.filteredPitch +=
            self.filter * (newPitch - self.filteredPitch)

            self.filteredRoll +=
            self.filter * (newRoll - self.filteredRoll)

            self.pitch = self.filteredPitch - self.pitchOffset
            self.roll = self.filteredRoll - self.rollOffset
            }
        }
    }

    func calibrate() {
        pitchOffset = filteredPitch
        rollOffset = filteredRoll

        UserDefaults.standard.set(pitchOffset, forKey: SettingsKeys.pitchOffset)
        UserDefaults.standard.set(rollOffset, forKey: SettingsKeys.rollOffset)

        pitch = 0
        roll = 0
    }

    isolated deinit {
        manager.stopDeviceMotionUpdates()
    }
}
