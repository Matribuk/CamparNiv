import SwiftUI

// MARK: - Dimensions personnalisables
struct DimensionsView: View {
    private enum Message {
        case invalidValue, wheelbaseOutOfRange, trackOutOfRange, saved
    }

    @AppStorage(SettingsKeys.wheelbase) private var empattement = DefaultDimensions.wheelbase
    @AppStorage(SettingsKeys.track) private var voie = DefaultDimensions.track
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var empattementCm = "400"
    @State private var voieCm = "180"
    @State private var message: Message?

    /// Valeur en mètres affichée en centimètres, avec le séparateur de la langue.
    private func centimetersText(_ meters: Double) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale.current
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0
        return formatter.string(from: NSNumber(value: (meters * 100 * 100).rounded() / 100)) ?? ""
    }

    private func field(_ title: Text, text: Binding<String>, identifier: String) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            : AnyLayout(HStackLayout())
        return layout {
            title
            if !dynamicTypeSize.isAccessibilitySize { Spacer() }
            HStack {
                TextField(text: text, prompt: Text(verbatim: "400")) { title }
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .accessibilityIdentifier(identifier)
                Text("cm")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? .infinity : 160)
        }
    }

    private func save() {
        switch DimensionsValidator.validate(wheelbaseCm: empattementCm, trackCm: voieCm, locale: .current) {
        case .failure(.invalidValue):
            message = .invalidValue
        case .failure(.wheelbaseOutOfRange):
            message = .wheelbaseOutOfRange
        case .failure(.trackOutOfRange):
            message = .trackOutOfRange
        case .success(let dimensions):
            empattement = dimensions.wheelbase
            voie = dimensions.track
            message = .saved
        }
    }

    @ViewBuilder
    private var messageText: some View {
        switch message {
        case .invalidValue: Text("Entrez deux valeurs positives en centimètres.")
        case .wheelbaseOutOfRange: Text("L’empattement doit être compris entre 150 et 800 cm.")
        case .trackOutOfRange: Text("La voie doit être comprise entre 100 et 300 cm.")
        case .saved: Text("Dimensions enregistrées.")
        case nil: EmptyView()
        }
    }

    var body: some View {
        Form {
            Section("Dimensions du camping-car") {
                field(Text("Empattement"), text: $empattementCm, identifier: "wheelbaseField")
                field(Text("Voie"), text: $voieCm, identifier: "trackField")

                Button("Enregistrer les dimensions", action: save)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("saveDimensionsButton")

                if message != nil {
                    messageText
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("dimensionsMessage")
                }
            }

            Section("Valeurs actuelles") {
                LabeledContent("Empattement") {
                    Text("\(empattement, specifier: "%.2f") m")
                }
                LabeledContent("Voie") {
                    Text("\(voie, specifier: "%.2f") m")
                }
            }
        }
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity)
        .navigationTitle("Dimensions")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            empattementCm = centimetersText(empattement)
            voieCm = centimetersText(voie)
        }
    }
}
