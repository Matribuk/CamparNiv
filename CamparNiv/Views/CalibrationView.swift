import SwiftUI

// MARK: - Écran de calibration
struct CalibrationView: View {
    @ObservedObject var motion: MotionManager

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                Image(systemName: "scope")
                    .font(.system(size: 70))
                    .foregroundStyle(.blue)
                    .accessibilityHidden(true)

                Text("CALIBRATION")
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)

                calibrationInstruction
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                VStack(spacing: 8) {
                    Text("Avant ↔️ arrière : \(motion.pitch, specifier: "%.2f")°")
                        .accessibilityIdentifier("calibrationPitchLabel")
                    Text("Gauche ↔️ droite : \(motion.roll, specifier: "%.2f")°")
                        .accessibilityIdentifier("calibrationRollLabel")
                }
                .font(.headline.monospacedDigit())

                Button {
                    motion.calibrate()
                } label: {
                    Text("CALIBRER")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
                .accessibilityIdentifier("calibrateButton")
            }
            .padding(.top, 30)
            .padding(.bottom, 16)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("Calibration")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var calibrationInstruction: some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            Text("À faire une seule fois, véhicule déjà à l’horizontale (vérifié avec un niveau) : posez l’iPad dans sa position habituelle dans le camping-car, puis calibrez pour enregistrer cette position comme référence. Ne recalibrez pas sur un terrain en pente.")
        } else {
            Text("À faire une seule fois, véhicule déjà à l’horizontale (vérifié avec un niveau) : posez l’iPhone dans sa position habituelle dans le camping-car, puis calibrez pour enregistrer cette position comme référence. Ne recalibrez pas sur un terrain en pente.")
        }
    }
}
