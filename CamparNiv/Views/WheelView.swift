import SwiftUI

// MARK: - Roue
struct WheelView: View {
    /// Position de la roue sur le véhicule.
    enum Position {
        case frontLeft, frontRight, rearLeft, rearRight

        var accessibilityIdentifier: String {
            switch self {
            case .frontLeft: "wheel.frontLeft"
            case .frontRight: "wheel.frontRight"
            case .rearLeft: "wheel.rearLeft"
            case .rearRight: "wheel.rearRight"
            }
        }

        var shortName: Text {
            switch self {
            case .frontLeft: Text("AV G")
            case .frontRight: Text("AV D")
            case .rearLeft: Text("AR G")
            case .rearRight: Text("AR D")
            }
        }

        /// Libellé VoiceOver : « Avant gauche : 3,1 centimètres ».
        func spokenLabel(height: Double?) -> Text {
            switch (self, height) {
            case (.frontLeft, let h?): Text("Avant gauche : \(h, specifier: "%.1f") centimètres")
            case (.frontRight, let h?): Text("Avant droite : \(h, specifier: "%.1f") centimètres")
            case (.rearLeft, let h?): Text("Arrière gauche : \(h, specifier: "%.1f") centimètres")
            case (.rearRight, let h?): Text("Arrière droite : \(h, specifier: "%.1f") centimètres")
            case (.frontLeft, nil): Text("Avant gauche : indisponible")
            case (.frontRight, nil): Text("Avant droite : indisponible")
            case (.rearLeft, nil): Text("Arrière gauche : indisponible")
            case (.rearRight, nil): Text("Arrière droite : indisponible")
            }
        }
    }

    let position: Position
    /// Hauteur en cm, ou `nil` quand aucune mesure n'est disponible.
    let height: Double?

    var body: some View {
        VStack(spacing: 4) {
            position.shortName
                .font(.caption.bold())

            Group {
                if let height {
                    Text("\(height, specifier: "%.1f")")
                } else {
                    Text(verbatim: "—")
                }
            }
            .font(.headline.monospacedDigit())

            Text("cm")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            (height ?? .infinity) < Leveling.levelWheelThreshold
            ? Color.green.opacity(0.18)
            : Color.blue.opacity(0.15)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(position.spokenLabel(height: height))
        .accessibilityIdentifier(position.accessibilityIdentifier)
    }
}
