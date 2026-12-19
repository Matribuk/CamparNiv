import SwiftUI

// MARK: - Dimensions personnalisables
struct DimensionsView: View {
    @AppStorage(SettingsKeys.wheelbase) private var empattement = DefaultDimensions.wheelbase
    @AppStorage(SettingsKeys.track) private var voie = DefaultDimensions.track

    @State private var empattementCm = "400"
    @State private var voieCm = "180"
    @State private var message = ""

    var body: some View {
        Form {
            Section("Dimensions du camping-car") {
                HStack {
                    Text("Empattement")
                    Spacer()
                    TextField("400", text: $empattementCm)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 90)
                    Text("cm")
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text("Voie")
                    Spacer()
                    TextField("180", text: $voieCm)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 90)
                    Text("cm")
                        .foregroundStyle(.secondary)
                }

                Button("Enregistrer les dimensions") {
                    guard
                        let empattementValue = Double(empattementCm),
                        let voieValue = Double(voieCm),
                        empattementValue > 0,
                        voieValue > 0
                    else {
                        message = "Entrez deux valeurs positives en centimètres."
                        return
                    }

                    empattement = empattementValue / 100
                    voie = voieValue / 100
                    message = "Dimensions enregistrées."
                }
                .frame(maxWidth: .infinity)

                if !message.isEmpty {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Valeurs actuelles") {
                LabeledContent("Empattement", value: String(format: "%.2f m", empattement))
                LabeledContent("Voie", value: String(format: "%.2f m", voie))
            }
        }
        .navigationTitle("Dimensions")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            empattementCm = String(Int((empattement * 100).rounded()))
            voieCm = String(Int((voie * 100).rounded()))
        }
    }
}
