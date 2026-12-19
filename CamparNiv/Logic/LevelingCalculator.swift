import Foundation

/// Constantes du code d'origine, mêmes valeurs, désormais nommées.
enum Leveling {
    /// En dessous de ce seuil (en degrés) sur les deux axes, le véhicule est « horizontal ».
    static let horizontalThreshold = 0.5
    /// Coefficient du filtre passe-bas appliqué aux angles bruts.
    static let filterCoefficient = 0.15
    /// Période de lecture du capteur et du minuteur, en secondes.
    static let updateInterval = 0.1
    /// En dessous de cette hauteur (en cm), la roue est affichée en vert.
    static let levelWheelThreshold = 0.05
}

/// Calcul géométrique pur des hauteurs de cales, sans interface ni capteur.
enum LevelingCalculator {

    /// Hauteur de cale pour chaque roue.
    ///
    /// Formule et signes repris tels quels du code d'origine (`calculateHeights`).
    /// - Parameters:
    ///   - pitch: tangage en degrés (avant ↔ arrière).
    ///   - roll: roulis en degrés (gauche ↔ droite).
    ///   - wheelbase: empattement en mètres.
    ///   - track: voie en mètres.
    /// - Returns: hauteurs en centimètres ; la roue la plus haute vaut 0.
    static func heights(
        pitch: Double,
        roll: Double,
        wheelbase: Double,
        track: Double
    ) -> WheelHeights {

        let pitchRad = pitch * .pi / 180
        let rollRad = roll * .pi / 180

        let longitudinal = tan(pitchRad) * wheelbase
        let transversal = tan(rollRad) * track

        // Correction du sens des hauteurs de cales
        let frontLeft = -(longitudinal / 2 + transversal / 2)
        let frontRight = -(longitudinal / 2 - transversal / 2)
        let rearLeft = -(-longitudinal / 2 + transversal / 2)
        let rearRight = -(-longitudinal / 2 - transversal / 2)

        let minimum = min(
            frontLeft,
            frontRight,
            rearLeft,
            rearRight
        )

        return WheelHeights(
            frontLeft: (frontLeft - minimum) * 100,
            frontRight: (frontRight - minimum) * 100,
            rearLeft: (rearLeft - minimum) * 100,
            rearRight: (rearRight - minimum) * 100
        )
    }

    /// Vrai si les deux inclinaisons sont strictement sous le seuil horizontal.
    static func isHorizontal(pitch: Double, roll: Double) -> Bool {
        abs(pitch) < Leveling.horizontalThreshold &&
        abs(roll) < Leveling.horizontalThreshold
    }
}
