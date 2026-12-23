import SwiftUI

/// A badge's painted medal: full colour once earned, a pale grey stamp before that.
struct BadgeMedal: View {
    let badge: Badge
    let isEarned: Bool

    var body: some View {
        if let medal = badge.medal {
            Image(decorative: medal)
                .resizable()
                .scaledToFit()
                .saturation(isEarned ? 1 : 0)
                .opacity(isEarned ? 1 : 0.35)
                .accessibilityHidden(true)
        } else {
            Image(systemName: badge.symbol)
                .font(.title)
                .foregroundStyle(isEarned ? badge.tint.ink : Theme.muted.opacity(0.6))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(isEarned ? badge.tint.color : Theme.well, in: .circle)
                .overlay { Circle().strokeBorder(isEarned ? badge.tint.ink.opacity(0.5) : Theme.hairline, lineWidth: 2) }
                .accessibilityHidden(true)
        }
    }
}
