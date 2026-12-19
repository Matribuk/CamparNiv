import SwiftUI

/// Écran principal (ex-ContentView du code d'origine).
struct LevelView: View {
    @ObservedObject var motion: MotionManager

    @AppStorage(SettingsKeys.wheelbase) private var empattement = DefaultDimensions.wheelbase
    @AppStorage(SettingsKeys.track) private var voie = DefaultDimensions.track
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Hauteur mesurée du contenu de l'écran principal (iPhone).
    @State private var contentHeight: CGFloat = 0
    /// Hauteur visible de la zone défilante, mesurée.
    @State private var viewportHeight: CGFloat = 0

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

    private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    /// Hauteur d'une roue, ou `nil` si le capteur est indisponible.
    private func wheelHeight(_ keyPath: KeyPath<WheelHeights, Double>) -> Double? {
        motion.isAvailable ? calage[keyPath: keyPath] : nil
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                // Le repère des capteurs reste lié à l'appareil : sur iPad en
                // paysage, le schéma (avant du véhicule en haut) serait faux.
                let ipadLandscape = isPad && proxy.size.width > proxy.size.height
                ScrollView {
                    content(ipadLandscape: ipadLandscape)
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                        .frame(maxWidth: horizontalSizeClass == .regular ? 980 : 640)
                        .frame(maxWidth: .infinity)
                }
                .onAppear { viewportHeight = proxy.size.height }
                .onChange(of: proxy.size.height) { _, height in viewportHeight = height }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        AboutView()
                    } label: {
                        Image(systemName: "info.circle")
                    }
                    .accessibilityLabel("À propos")
                    .accessibilityIdentifier("aboutButton")
                }
            }
        }
    }

    @ViewBuilder
    private func content(ipadLandscape: Bool) -> some View {
        if horizontalSizeClass == .regular {
            HStack(alignment: .top, spacing: 24) {
                VStack(spacing: 12) {
                    if ipadLandscape { landscapeNotice } else { scheme }
                    placementHint
                    reminder
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 16) {
                    statusSection
                    settingsSection
                }
                .frame(maxWidth: .infinity)
            }
        } else {
            VStack(spacing: 16) {
                statusSection
                if ipadLandscape {
                    landscapeNotice
                } else {
                    scheme
                        .frame(maxHeight: compactSchemeMaxHeight)
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { schemeHeight = $0 }
                }
                placementHint
                reminder
                settingsSection
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
        }
    }

    /// Hauteur mesurée du schéma (iPhone).
    @State private var schemeHeight: CGFloat = 0

    /// Hauteur de l'écran principal hors schéma, marges verticales
    /// (2 × 12 pt) comprises. Recalculée à partir des deux dernières
    /// mesures : la mise en page converge quand le contenu remplit
    /// exactement la zone visible.
    private var nonSchemeHeight: CGFloat { contentHeight - schemeHeight + 24 }

    /// iPhone : le schéma rétrécit juste assez (ratio conservé) pour que
    /// l'écran principal tienne sans défiler, sans descendre sous un
    /// minimum lisible ; en dessous, l'écran défile. Aux tailles de texte
    /// d'accessibilité, pas de limite.
    private var compactSchemeMaxHeight: CGFloat? {
        guard !dynamicTypeSize.isAccessibilitySize,
              viewportHeight > 0, contentHeight > 0, schemeHeight > 0 else { return nil }
        return max(Self.minimumSchemeHeight, viewportHeight - nonSchemeHeight)
    }

    private static let minimumSchemeHeight: CGFloat = 260

    // MARK: Inclinaisons et état

    @ViewBuilder
    private var statusSection: some View {
        if motion.isAvailable {
            // Inclinaisons
            VStack(spacing: 6) {
                Text("Avant ↔️ arrière : \(motion.pitch, specifier: "%.2f")°")
                    .accessibilityIdentifier("pitchLabel")

                Text("Gauche ↔️ droite : \(motion.roll, specifier: "%.2f")°")
                    .accessibilityIdentifier("rollLabel")
            }
            .font(.headline.monospacedDigit())

            // État
            Group {
                if horizontal {
                    Text("🟢 HORIZONTAL")
                } else {
                    Text("🟠 AJUSTER LES CALES")
                }
            }
            .font(.title2.bold())
            .multilineTextAlignment(.center)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(
                horizontal
                ? Color.green.opacity(0.15)
                : Color.orange.opacity(0.15)
            )
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .accessibilityIdentifier("statusBanner")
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
            .accessibilityIdentifier("statusBanner")
        }
    }

    // MARK: Schéma véhicule et roues

    /// Dimensionné en proportion de la largeur disponible, ratio conservé.
    private var scheme: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let wheelWidth = width * 0.17
            let inset = width * 0.025
            ZStack {
                CamperTopView()
                    .frame(maxWidth: width * 0.5, maxHeight: proxy.size.height * 0.85)

                wheel(.frontLeft, \.frontLeft, width: wheelWidth)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                wheel(.frontRight, \.frontRight, width: wheelWidth)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                wheel(.rearLeft, \.rearLeft, width: wheelWidth)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                wheel(.rearRight, \.rearRight, width: wheelWidth)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            }
            .padding(inset)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .aspectRatio(0.95, contentMode: .fit)
        .background(Color.gray.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func wheel(
        _ position: WheelView.Position,
        _ keyPath: KeyPath<WheelHeights, Double>,
        width: Double
    ) -> some View {
        WheelView(position: position, height: wheelHeight(keyPath))
            .frame(width: width)
    }

    /// iPad en paysage : pas de schéma (il serait pivoté par rapport au
    /// capteur) ; consigne et valeurs nommées, jamais placées à tort.
    private var landscapeNotice: some View {
        VStack(spacing: 12) {
            Label("Posez l’iPad à plat en portrait, haut de l’iPad vers l’avant du véhicule.", systemImage: "rectangle.portrait.rotate")
                .font(.headline)
                .multilineTextAlignment(.center)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 10)], spacing: 10) {
                WheelView(position: .frontLeft, height: wheelHeight(\.frontLeft))
                WheelView(position: .frontRight, height: wheelHeight(\.frontRight))
                WheelView(position: .rearLeft, height: wheelHeight(\.rearLeft))
                WheelView(position: .rearRight, height: wheelHeight(\.rearRight))
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.gray.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var placementHint: some View {
        Group {
            if isPad {
                Text("Haut de l’iPad vers l’avant du véhicule")
            } else {
                Text("Haut de l’iPhone vers l’avant du véhicule")
            }
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
        .accessibilityIdentifier("placementHint")
    }

    private var reminder: some View {
        Text("Valeurs indicatives. Vérifiez toujours le calage avant de descendre du véhicule.")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .accessibilityIdentifier("reminderText")
    }

    // MARK: Réglages en bas

    private var settingsSection: some View {
        VStack(spacing: 16) {
            NavigationLink {
                DimensionsView()
            } label: {
                Label("Dimensions du véhicule", systemImage: "ruler")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("dimensionsButton")

            // Valeurs personnalisées
            Text("Empattement : \(empattement, specifier: "%.2f") m    •    Voie : \(voie, specifier: "%.2f") m")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            // Calibration du gyroscope
            NavigationLink {
                CalibrationView(motion: motion)
            } label: {
                Label("Calibration du gyroscope", systemImage: "scope")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("calibrationButton")
        }
    }
}
