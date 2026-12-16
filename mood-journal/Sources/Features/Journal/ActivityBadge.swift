import SwiftUI

/// An activity's icon in a circle: plum and filled when picked or shown on a card, quiet when off.
struct ActivityBadge: View {
    let activity: Activity
    var isOn = true
    let size: CGFloat

    var body: some View {
        Image(systemName: activity.symbol)
            .font(.system(size: size * 0.42, weight: .semibold))
            .foregroundStyle(isOn ? Theme.onPlum : Theme.plum)
            .frame(width: size, height: size)
            .background(isOn ? Theme.plum : Theme.card, in: .circle)
            .overlay {
                if !isOn { Circle().stroke(Theme.hairline) }
            }
            .accessibilityHidden(true)
    }
}
