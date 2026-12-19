import SwiftUI

@main
struct CamparNivApp: App {
    private let configuration: LaunchConfiguration
    private let store: UserDefaults
    @StateObject private var motion: MotionManager

    init() {
        let configuration = LaunchConfiguration()
        let store = configuration.makeStore()
        self.configuration = configuration
        self.store = store
        _motion = StateObject(wrappedValue: configuration.makeMotionManager(store: store))
    }

    var body: some Scene {
        WindowGroup {
            LevelView(motion: motion)
                .defaultAppStorage(store)
                .preferredColorScheme(configuration.demoColorScheme)
        }
    }
}
