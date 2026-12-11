import SwiftUI

/// Juno or Remy in a pose, on a soft round stage so the white-free cutouts sit well in light and dark.
struct PartnerArt: View {
    let partner: Partner
    let pose: String
    var stage = true

    var body: some View {
        Image(decorative: partner.art(pose))
            .resizable()
            .scaledToFit()
            .background {
                if stage {
                    Circle()
                        .fill(Theme.well)
                        .scaleEffect(0.86)
                        .offset(y: 8)
                }
            }
            .accessibilityHidden(true)
    }
}
