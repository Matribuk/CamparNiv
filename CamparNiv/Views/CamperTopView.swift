import SwiftUI

// MARK: - Véhicule vue de dessus
struct CamperTopView: View {
    var body: some View {
        Image("CampingCar")
            .renderingMode(.original)
            .resizable()
            .scaledToFit()
            .layoutPriority(1)
            .accessibilityLabel("Camping-car vu de dessus")
    }
}
