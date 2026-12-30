import SwiftUI

/// Awards on Progress: the newest ones, and the next one with how far along it is.
struct AwardsCard: View {
    let earned: [EarnedAward]
    let sessions: [WorkoutSession]
    let bestStreak: Int
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Newest first.
    private var newest: [Award] {
        earned.sorted { $0.earnedAt > $1.earnedAt }.compactMap { Award(rawValue: $0.award) }
    }

    /// The award that is closest, as a part of its goal.
    private var next: (award: Award, count: Int)? {
        let have = Set(earned.map(\.award))
        return Award.allCases
            .filter { !have.contains($0.rawValue) }
            .map { ($0, $0.count(in: sessions, bestStreak: bestStreak)) }
            .max { Double($0.1) / Double($0.0.goal) < Double($1.1) / Double($1.0.goal) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if !newest.isEmpty {
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(newest.prefix(4)) { AwardBadge(award: $0, isEarned: true) }
                    // Empty places keep the badges the same size when there are fewer than four.
                    ForEach(0..<max(0, 4 - newest.count), id: \.self) { _ in
                        Circle().fill(Theme.well).aspectRatio(1, contentMode: .fit)
                    }
                }
            }
            if let next {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    let layout = typeSize.isAccessibilitySize
                        ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                        : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
                    layout {
                        Text("Next: \(next.award.title)")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        if !typeSize.isAccessibilitySize { Spacer(minLength: Theme.Spacing.xs) }
                        Text(next.award.progressText(next.count))
                            .font(Theme.Typeface.callout.monospacedDigit())
                            .foregroundStyle(Theme.secondary)
                    }
                    ProgressBar(value: Double(next.count) / Double(next.award.goal))
                }
            }
            HStack {
                Text("See all awards").font(Theme.Typeface.callout.weight(.semibold))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Theme.accent)
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}
