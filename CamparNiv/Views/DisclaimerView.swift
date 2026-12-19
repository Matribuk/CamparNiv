import SwiftUI

// Lot 2 : écran d'avertissement (texte de l'annexe A du brief, FR/EN),
// également relisible depuis « À propos » (onAccept == nil).
struct DisclaimerView: View {
    /// Appelé quand l'utilisateur accepte ; `nil` en simple relecture.
    var onAccept: (() -> Void)?

    var body: some View {
        VStack(spacing: 24) {
            Text("Avant de commencer")
                .font(.title.bold())
            if let onAccept {
                Button("J’ai compris", action: onAccept)
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding()
    }
}
