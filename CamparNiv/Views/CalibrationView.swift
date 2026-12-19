import SwiftUI

// MARK: - Écran de calibration
struct CalibrationView: View {
    @ObservedObject var motion: MotionManager

    var body: some View {
        VStack(spacing: 28) {
            Image(systemName: "scope")
                .font(.system(size: 70))
                .foregroundStyle(.blue)

            Text("CALIBRATION")
                .font(.largeTitle.bold())

            Text("Posez l’iPhone dans sa position habituelle dans le camping-car, puis calibrez cette position comme référence.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            VStack(spacing: 8) {
                Text(String(format: "Avant ↔️ arrière : %.2f°", motion.pitch))
                Text(String(format: "Gauche ↔️ droite : %.2f°", motion.roll))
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

            Spacer()
        }
        .padding(.top, 30)
        .navigationTitle("Calibration")
        .navigationBarTitleDisplayMode(.inline)
    }
}
