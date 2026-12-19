import Foundation

/// Dimensions du véhicule, en mètres.
struct VehicleDimensions: Equatable, Sendable {
    let wheelbase: Double
    let track: Double
}

/// Erreur de saisie des dimensions.
enum DimensionsValidationError: Error, Equatable, Sendable {
    /// Valeur vide, non numérique, nulle ou négative.
    case invalidValue
}

/// Validation des dimensions saisies en centimètres.
enum DimensionsValidator {

    /// Valide les deux saisies (en cm) et les convertit en mètres.
    /// Règle du code d'origine : deux nombres strictement positifs.
    static func validate(
        wheelbaseCm: String,
        trackCm: String
    ) -> Result<VehicleDimensions, DimensionsValidationError> {
        guard
            let wheelbase = Double(wheelbaseCm),
            let track = Double(trackCm),
            wheelbase > 0,
            track > 0
        else {
            return .failure(.invalidValue)
        }
        return .success(VehicleDimensions(wheelbase: wheelbase / 100, track: track / 100))
    }
}
