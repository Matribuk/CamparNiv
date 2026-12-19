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
    /// Empattement hors de la plage vraisemblable.
    case wheelbaseOutOfRange
    /// Voie hors de la plage vraisemblable.
    case trackOutOfRange
}

/// Validation des dimensions saisies en centimètres.
enum DimensionsValidator {

    /// Plage vraisemblable de l'empattement, en cm (bornes incluses).
    static let wheelbaseRangeCm: ClosedRange<Double> = 150...800
    /// Plage vraisemblable de la voie, en cm (bornes incluses).
    static let trackRangeCm: ClosedRange<Double> = 100...300

    /// Lit un nombre décimal saisi par l'utilisateur.
    ///
    /// Accepte la virgule ou le point comme séparateur décimal (quelle que
    /// soit la langue, plus le séparateur propre à `locale`), au plus un
    /// séparateur, et uniquement des chiffres. Refuse le vide, les signes,
    /// les exposants, « inf » ou « nan ».
    static func parse(_ text: String, locale: Locale = .current) -> Double? {
        var normalized = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let separator = locale.decimalSeparator, separator != "." {
            normalized = normalized.replacingOccurrences(of: separator, with: ".")
        }
        normalized = normalized.replacingOccurrences(of: ",", with: ".")

        let parts = normalized.split(separator: ".", omittingEmptySubsequences: false)
        guard
            !normalized.isEmpty,
            parts.count <= 2,
            parts.allSatisfy({ $0.allSatisfy(\.isASCIIDigit) }),
            parts.contains(where: { !$0.isEmpty })
        else {
            return nil
        }
        return Double(normalized)
    }

    /// Valide les deux saisies (en cm) et les convertit en mètres.
    ///
    /// Règle d'origine : deux nombres strictement positifs. Ajouts : séparateur
    /// décimal virgule ou point, et bornes de vraisemblance.
    static func validate(
        wheelbaseCm: String,
        trackCm: String,
        locale: Locale = .current
    ) -> Result<VehicleDimensions, DimensionsValidationError> {
        guard
            let wheelbase = parse(wheelbaseCm, locale: locale),
            let track = parse(trackCm, locale: locale),
            wheelbase > 0,
            track > 0
        else {
            return .failure(.invalidValue)
        }
        guard wheelbaseRangeCm.contains(wheelbase) else {
            return .failure(.wheelbaseOutOfRange)
        }
        guard trackRangeCm.contains(track) else {
            return .failure(.trackOutOfRange)
        }
        return .success(VehicleDimensions(wheelbase: wheelbase / 100, track: track / 100))
    }
}

private extension Character {
    var isASCIIDigit: Bool { ("0"..."9").contains(self) }
}
