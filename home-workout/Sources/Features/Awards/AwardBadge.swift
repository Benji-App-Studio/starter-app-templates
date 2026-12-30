import SwiftUI

/// The picture of an award on a round field. Not earned yet: gray and faint.
struct AwardBadge: View {
    let award: Award
    let isEarned: Bool

    var body: some View {
        Circle()
            .fill(isEarned ? Theme.accentSoft : Theme.well)
            .overlay {
                Image(decorative: award.badge)
                    .resizable()
                    .scaledToFit()
                    .scaleEffect(0.62)
                    .grayscale(isEarned ? 0 : 1)
                    .opacity(isEarned ? 1 : 0.35)
            }
            .aspectRatio(1, contentMode: .fit)
            .accessibilityHidden(true)
    }
}
