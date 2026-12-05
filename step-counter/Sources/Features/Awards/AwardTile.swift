import SwiftUI

/// A badge with its title, for the awards grid.
struct AwardTile: View {
    let status: AwardStatus

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            AwardBadge(status: status)
            Text(status.award.title)
                .font(Theme.Typeface.micro)
                .foregroundStyle(status.isEarned ? Theme.ink : Theme.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2, reservesSpace: true)
                .padding(.top, Theme.Spacing.xxs)
        }
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(status.award.title)
        .accessibilityValue(status.isEarned ? "Earned" : "\(Int(status.progress * 100)) percent there")
    }
}
