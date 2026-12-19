import SwiftUI

// MARK: - Roue
struct WheelView: View {
    let name: String
    let height: Double

    var body: some View {
        VStack(spacing: 4) {
            Text(name)
                .font(.caption.bold())

            Text(String(format: "%.1f", height))
                .font(.headline.monospacedDigit())

            Text("cm")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(width: 58)
        .padding(.vertical, 8)
        .background(
            height < Leveling.levelWheelThreshold
            ? Color.green.opacity(0.18)
            : Color.blue.opacity(0.15)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
