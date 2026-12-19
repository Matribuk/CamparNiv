import SwiftUI

/// Affiche l'avertissement tant qu'il n'est pas accepté, puis l'écran principal.
struct RootView: View {
    @ObservedObject var motion: MotionManager
    @AppStorage(SettingsKeys.disclaimerAccepted) private var disclaimerAccepted = false

    var body: some View {
        if disclaimerAccepted {
            LevelView(motion: motion)
        } else {
            DisclaimerView {
                disclaimerAccepted = true
            }
        }
    }
}
