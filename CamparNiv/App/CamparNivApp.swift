import SwiftUI

@main
struct CamparNivApp: App {
    private let configuration: LaunchConfiguration
    private let store: UserDefaults
    @StateObject private var motion: MotionManager
    @Environment(\.scenePhase) private var scenePhase

    init() {
        let configuration = LaunchConfiguration()
        let store = configuration.makeStore()
        if configuration.isDemo && configuration.demoAcceptsDisclaimer {
            DisclaimerState(defaults: store).accept()
        }
        self.configuration = configuration
        self.store = store
        _motion = StateObject(wrappedValue: configuration.makeMotionManager(store: store))
    }

    var body: some Scene {
        WindowGroup {
            RootView(motion: motion)
                .defaultAppStorage(store)
                .preferredColorScheme(configuration.demoColorScheme)
        }
        .onChange(of: scenePhase) { _, phase in
            // Pas de capteur ni de minuteur en arrière-plan.
            switch phase {
            case .active: motion.start()
            case .background: motion.stop()
            default: break
            }
        }
    }
}
