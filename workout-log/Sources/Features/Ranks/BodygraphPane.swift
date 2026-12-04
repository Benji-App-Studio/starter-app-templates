import SwiftUI

/// The ranked bodygraph: front and back coloured by each muscle group's tier, and a row per group.
/// Free users see it blurred behind an Unlock with Pro button.
struct BodygraphPane: View {
    let muscleRanks: [MuscleRank]
    let isLocked: Bool
    let onUnlock: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            Text("Ranked bodygraph")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            ZStack(alignment: .top) {
                analysis
                    .blur(radius: isLocked ? Theme.Spacing.sm : 0)
                    .accessibilityHidden(isLocked)
                    .allowsHitTesting(!isLocked)
                if isLocked {
                    lockedOverlay
                        .transition(.opacity)
                }
            }
        }
    }

    private var analysis: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            BodyMap { muscle in
                muscleRanks.first { $0.muscle == muscle }?.tier?.ranksTint ?? Theme.bodyBase
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.md)
            .accessibilityLabel(mapLabel)
            Text("Muscle rankings")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            ForEach(muscleRanks) { MuscleRankRow(rank: $0) }
        }
    }

    private var lockedOverlay: some View {
        VStack(spacing: Theme.Spacing.md) {
            Mascot(pose: .thumbs, size: Theme.Size.ranksLockMascot)
                .accessibilityHidden(true)
            Text("See every muscle's rank")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text("Pro colours your bodygraph by tier and shows which groups are holding you back.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            PrimaryButton(title: "Unlock with Pro", systemImage: "lock.open.fill", action: onUnlock)
        }
        .padding(Theme.Spacing.lg)
        .cardBackground(radius: Theme.Radius.hero)
        .padding(.horizontal, Theme.Spacing.md)
    }

    private var mapLabel: String {
        let ranked = muscleRanks.compactMap { rank in rank.tier.map { "\(rank.muscle.rawValue) \($0.title)" } }
        return ranked.isEmpty ? "Body map, no muscle groups ranked yet" : "Body map. " + ranked.joined(separator: ", ")
    }
}
