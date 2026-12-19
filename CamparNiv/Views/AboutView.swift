import SwiftUI

// MARK: - À propos
struct AboutView: View {
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
    }

    private var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—"
    }

    /// Les pages du site existent en français à la racine et en anglais sous `/en/`.
    private func url(_ page: String) -> URL {
        let isFrench = Bundle.main.preferredLocalizations.first?.hasPrefix("fr") ?? true
        let base = "https://matribuk.github.io/CamparNiv/" + (isFrench ? "" : "en/")
        return URL(string: base + page)!
    }

    var body: some View {
        Form {
            Section {
                LabeledContent("Version") {
                    Text(verbatim: "\(version) (\(build))")
                }
                Text("Jean-Louis Poncet et Antonin Leprest")
                Text("Édité par LEPREST")
            }

            Section {
                Link("Site et assistance", destination: url(""))
                Link("Politique de confidentialité", destination: url("privacy.html"))
                Link("Mentions légales", destination: url("legal.html"))
                Link(destination: URL(string: "mailto:contact@leprest.com")!) {
                    LabeledContent("Contact") {
                        Text(verbatim: "contact@leprest.com")
                    }
                }
            }

            Section {
                NavigationLink("Relire l’avertissement") {
                    DisclaimerView(onAccept: nil)
                }
            }
        }
        .navigationTitle("À propos")
        .navigationBarTitleDisplayMode(.inline)
    }
}
