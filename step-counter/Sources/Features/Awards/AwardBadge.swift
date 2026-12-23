import SwiftUI

/// A hexagon badge: tier colour when earned, a progress ring of grey when not.
struct AwardBadge: View {
    let status: AwardStatus
    var size: CGFloat = Theme.Size.badge

    var body: some View {
        ZStack {
            Hexagon()
                .fill(status.isEarned ? status.award.tier.color : Theme.Tier.locked)
            Hexagon()
                .stroke(.white.opacity(status.isEarned ? 0.35 : 0), lineWidth: 2)
                .padding(size * 0.08)
            Image(systemName: status.award.symbol)
                .font(.system(size: size * 0.36, weight: .bold))
                .foregroundStyle(status.isEarned ? .white : Theme.muted)
        }
        .frame(width: size, height: size * 1.1)
        .overlay(alignment: .bottom) {
            if !status.isEarned && status.progress > 0 {
                Meter(value: status.progress, tint: status.award.tier.color, height: Theme.Size.meterThin)
                    .frame(width: size * 0.6)
                    .offset(y: Theme.Spacing.xs)
            }
        }
        .accessibilityHidden(true)
    }
}
