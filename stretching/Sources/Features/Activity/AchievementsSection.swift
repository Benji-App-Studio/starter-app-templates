import SwiftData
import SwiftUI

/// Earned achievements (from your classes and photos) and the milestones you reported, with
/// Report an achievement.
struct AchievementsSection: View {
    let stats: StretchStats
    let photoCount: Int
    let reported: [ReportedAchievement]
    let onReport: () -> Void
    @State private var viewing: ReportedAchievement?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Three badges a row, one at the accessibility text sizes.
    private var columns: [GridItem] {
        typeSize.isAccessibilitySize
            ? [GridItem(.flexible())]
            : [GridItem(.adaptive(minimum: 100), spacing: Theme.Spacing.sm)]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Achievements")
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(AchievementKind.earnable) { kind in
                    AchievementBadge(kind: kind, isEarned: stats.earned(kind, photos: photoCount), date: nil)
                }
            }
            SectionHeader(title: "My milestones")
                .padding(.top, Theme.Spacing.xs)
            if reported.isEmpty {
                Text("Reached a split or touched your toes? Report it with a date and a photo to keep a record.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            } else {
                LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                    ForEach(reported) { item in
                        if let kind = item.kind {
                            Button { viewing = item } label: {
                                AchievementBadge(kind: kind, isEarned: true, date: item.date)
                            }
                            .buttonStyle(PressStyle())
                        }
                    }
                }
            }
            SecondaryButton(title: "Report an achievement", action: onReport)
        }
        .sheet(item: $viewing) { item in
            ReportedAchievementView(item: item)
        }
    }
}
