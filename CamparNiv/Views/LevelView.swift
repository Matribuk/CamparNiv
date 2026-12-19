import SwiftUI

/// Écran principal (ex-ContentView du code d'origine).
struct LevelView: View {
    @ObservedObject var motion: MotionManager

    @AppStorage(SettingsKeys.wheelbase) private var empattement = DefaultDimensions.wheelbase
    @AppStorage(SettingsKeys.track) private var voie = DefaultDimensions.track

    var calage: WheelHeights {
        LevelingCalculator.heights(
            pitch: motion.pitch,
            roll: motion.roll,
            wheelbase: empattement,
            track: voie
        )
    }

    var horizontal: Bool {
        LevelingCalculator.isHorizontal(pitch: motion.pitch, roll: motion.roll)
    }

    /// Hauteur d'une roue, ou `nil` si le capteur est indisponible.
    private func wheelHeight(_ keyPath: KeyPath<WheelHeights, Double>) -> Double? {
        motion.isAvailable ? calage[keyPath: keyPath] : nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {

                    if motion.isAvailable {
                        // Inclinaisons
                        VStack(spacing: 6) {
                            Text(String(
                                format: "Avant ↔️ arrière : %.2f°",
                                motion.pitch
                            ))

                            Text(String(
                                format: "Gauche ↔️ droite : %.2f°",
                                motion.roll
                            ))
                        }
                        .font(.headline.monospacedDigit())

                        // État
                        Text(horizontal
                             ? "🟢 HORIZONTAL"
                             : "🟠 AJUSTER LES CALES")
                        .font(.title2.bold())
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(
                            horizontal
                            ? Color.green.opacity(0.15)
                            : Color.orange.opacity(0.15)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                    } else {
                        // Capteur indisponible : un message plutôt que des zéros trompeurs.
                        Label(
                            "Capteur de mouvement indisponible sur cet appareil : les hauteurs de cales ne peuvent pas être calculées.",
                            systemImage: "exclamationmark.triangle"
                        )
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(Color.orange.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                    }

                    // Photo et quatre roues
                    ZStack {
                        CamperTopView()

                        VStack {
                            HStack(spacing: 14) {
                                WheelView(name: "AV G", height: wheelHeight(\.frontLeft))

                                Spacer()
                                    .frame(width: 150)

                                WheelView(name: "AV D", height: wheelHeight(\.frontRight))
                            }

                            Spacer(minLength: 80)

                            HStack(spacing: 14) {
                                WheelView(name: "AR G", height: wheelHeight(\.rearLeft))

                                Spacer()
                                    .frame(width: 150)

                                WheelView(name: "AR D", height: wheelHeight(\.rearRight))
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 8)
                    }
                    .frame(height: 340)
                    .frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    // Réglages en bas
                    NavigationLink {
                        DimensionsView()
                    } label: {
                        Label("Dimensions du véhicule", systemImage: "ruler")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)

                    // Valeurs personnalisées
                    Text(String(
                        format: "Empattement : %.2f m    •    Voie : %.2f m",
                        empattement,
                        voie
                    ))
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                    // Calibration du gyroscope
                    NavigationLink {
                        CalibrationView(motion: motion)
                    } label: {
                        Label("Calibration du gyroscope", systemImage: "scope")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
