import Foundation

/// Clés UserDefaults, identiques à celles du code d'origine.
enum SettingsKeys {
    static let wheelbase = "CamparNiv.empattement"
    static let track = "CamparNiv.voie"
    static let pitchOffset = "CamparNiv.pitchOffset"
    static let rollOffset = "CamparNiv.rollOffset"
}

/// Valeurs par défaut du code d'origine, en mètres.
enum DefaultDimensions {
    static let wheelbase = 4.00
    static let track = 1.80
}

extension SettingsKeys {
    /// Vrai une fois l'avertissement de premier lancement accepté.
    static let disclaimerAccepted = "CamparNiv.disclaimerAccepted"
}

/// État de l'avertissement de premier lancement.
struct DisclaimerState {
    let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// Vrai si l'avertissement a déjà été accepté : il n'est plus affiché.
    var isAccepted: Bool { defaults.bool(forKey: SettingsKeys.disclaimerAccepted) }

    /// À afficher tant qu'il n'a pas été accepté.
    var needsDisplay: Bool { !isAccepted }

    func accept() {
        defaults.set(true, forKey: SettingsKeys.disclaimerAccepted)
    }
}
