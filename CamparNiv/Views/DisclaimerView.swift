import SwiftUI

// Écran d'avertissement (texte de l'annexe A du brief, FR/EN), également
// relisible depuis « À propos » (onAccept == nil).
struct DisclaimerView: View {
    /// Appelé quand l'utilisateur accepte ; `nil` en simple relecture.
    var onAccept: (() -> Void)?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Avant de commencer")
                    .font(.title.bold())
                    .accessibilityAddTraits(.isHeader)

                Text("CamparNiv estime la hauteur de cales à partir des capteurs de l’appareil et des dimensions que vous saisissez. Ces valeurs sont indicatives : elles dépendent de la position de l’appareil, de son étalonnage et de la précision des capteurs. Elles ne remplacent ni un niveau, ni votre propre vérification.")

                Text("Vous restez seul responsable du calage et de l’immobilisation du véhicule : frein de stationnement serré, cales adaptées au poids, sol stable, personne à proximité des roues pendant la manœuvre.")

                Text("Dans les limites autorisées par la loi, l’éditeur de CamparNiv (Antonin Leprest EI, LEPREST) ne saurait être tenu responsable des dommages résultant de l’utilisation de ces valeurs. Rien ici n’exclut une responsabilité que la loi interdit d’écarter, notamment en cas de dommage corporel.")
            }
            .frame(maxWidth: 640, alignment: .leading)
            .frame(maxWidth: .infinity)
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            if let onAccept {
                Button(action: onAccept) {
                    Text("J’ai compris")
                        .font(.headline)
                        .frame(maxWidth: 400)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("disclaimerAcceptButton")
                .padding()
                .frame(maxWidth: .infinity)
                .background(.bar)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
