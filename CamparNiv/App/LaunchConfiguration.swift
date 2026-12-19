import SwiftUI

/// Réglages lus dans les arguments de lancement.
///
/// Mode démo (simulateur, tests d'interface, captures) :
/// `-demoMode 1 -demoPitch 1.8 -demoRoll -0.9`.
/// Options : `-demoColorScheme dark|light`, `-demoAcceptDisclaimer 1`,
/// `-demoWheelbaseCm 380 -demoTrackCm 205` (dimensions préréglées).
/// Aucun réglage visible pour l'utilisateur final.
struct LaunchConfiguration {
    static let demoSuiteName = "fr.leprest.camparniv.demo"

    let isDemo: Bool
    let demoPitch: Double
    let demoRoll: Double
    let demoColorScheme: ColorScheme?
    let demoAcceptsDisclaimer: Bool
    let demoWheelbaseCm: Double?
    let demoTrackCm: Double?

    /// Les valeurs sont lues directement dans la liste des arguments : le
    /// domaine d'arguments de UserDefaults prendrait `-0.9` pour une clé.
    init(arguments: [String] = ProcessInfo.processInfo.arguments) {
        func value(_ key: String) -> String? {
            guard let index = arguments.firstIndex(of: "-" + key),
                  arguments.indices.contains(index + 1) else { return nil }
            return arguments[index + 1]
        }
        func flag(_ key: String) -> Bool {
            ["1", "YES", "true"].contains(value(key) ?? "")
        }

        isDemo = flag("demoMode")
        demoPitch = value("demoPitch").flatMap(Double.init) ?? 0
        demoRoll = value("demoRoll").flatMap(Double.init) ?? 0
        demoAcceptsDisclaimer = flag("demoAcceptDisclaimer")
        demoWheelbaseCm = value("demoWheelbaseCm").flatMap(Double.init)
        demoTrackCm = value("demoTrackCm").flatMap(Double.init)
        switch value("demoColorScheme") {
        case "dark": demoColorScheme = .dark
        case "light": demoColorScheme = .light
        default: demoColorScheme = nil
        }
    }

    /// Stockage des réglages : réel hors démo ; en démo, un domaine séparé
    /// remis à zéro à chaque lancement, pour ne jamais toucher aux réglages
    /// réels et partir d'un état connu.
    func makeStore() -> UserDefaults {
        guard isDemo, let demo = UserDefaults(suiteName: Self.demoSuiteName) else {
            return .standard
        }
        demo.removePersistentDomain(forName: Self.demoSuiteName)
        return demo
    }

    /// Prépare le stockage de démonstration (avertissement, dimensions).
    func prepareDemoStore(_ store: UserDefaults) {
        guard isDemo else { return }
        if demoAcceptsDisclaimer {
            DisclaimerState(defaults: store).accept()
        }
        if let demoWheelbaseCm {
            store.set(demoWheelbaseCm / 100, forKey: SettingsKeys.wheelbase)
        }
        if let demoTrackCm {
            store.set(demoTrackCm / 100, forKey: SettingsKeys.track)
        }
    }

    @MainActor
    func makeMotionManager(store: UserDefaults) -> MotionManager {
        if isDemo {
            return MotionManager(
                provider: DemoMotionProvider(pitch: demoPitch, roll: demoRoll),
                defaults: store,
                seedsFilterWithFirstSample: true
            )
        }
        return MotionManager(provider: CoreMotionProvider(), defaults: store)
    }
}
