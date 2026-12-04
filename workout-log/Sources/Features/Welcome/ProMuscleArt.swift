import SwiftUI

/// Pro tour page two: a phone with a ranked muscle banner over the body map, chest lit.
struct ProMuscleArt: View {
    var body: some View {
        ProPhoneFrame {
            HStack(spacing: Theme.Spacing.sm) {
                RankCrest(tier: .gold, size: Theme.Size.rankSmall)
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text("Chest")
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                    Text(RankTier.gold.title.uppercased())
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.gold)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(Theme.Spacing.sm)
            .background(Theme.accentTint, in: .rect(cornerRadius: Theme.Radius.table))
            BodyMap(height: Theme.Size.proPhoneBodyMap) { group in group == .chest ? Theme.accent : Theme.bodyBase }
        }
        .accessibilityHidden(true)
    }
}
