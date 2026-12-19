import Foundation

/// Hauteur de cale à placer sous chaque roue, en centimètres.
struct WheelHeights: Equatable, Sendable {
    let frontLeft: Double
    let frontRight: Double
    let rearLeft: Double
    let rearRight: Double
}
