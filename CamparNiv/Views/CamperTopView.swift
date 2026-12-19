import SwiftUI

// MARK: - Véhicule vue de dessus
struct CamperTopView: View {
    var body: some View {
        Image("CampingCar")
            .renderingMode(.original)
            .resizable()
            .scaledToFit()
            .frame(width: 150, height: 290)
            .layoutPriority(1)
            .accessibilityLabel("Camping-car vu de dessus")
    }
}
