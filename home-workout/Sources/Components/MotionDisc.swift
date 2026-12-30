import SwiftUI

/// A partner doing a move in a white disc, as in the player. The clips of the moves have a white
/// background, so they need white around them in light and in dark.
struct MotionDisc: View {
    let partner: Partner
    let pose: String
    var isPlaying = true

    var body: some View {
        Circle()
            .fill(.white)
            .overlay {
                PartnerMotion(partner: partner, pose: pose, isPlaying: isPlaying)
                    // The figure stays clear of the round edge.
                    .scaleEffect(0.84)
            }
            .clipShape(.circle)
            .overlay { Circle().strokeBorder(Theme.hairline) }
            .aspectRatio(1, contentMode: .fit)
            // A new move or partner starts from its own still.
            .id(partner.art(pose))
            .accessibilityHidden(true)
    }
}
