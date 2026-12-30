import SwiftUI

/// One category as a timeline of goals with their progress.
struct GoalCategoryView: View {
    @Environment(AppModel.self) private var model
    let category: GoalCategory

    var body: some View {
        SnapshotReader(tick: .seconds(10)) { _, snapshot in
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(category.title)
                            .font(Theme.Typeface.masthead)
                            .foregroundStyle(category.tint)
                            .accessibilityAddTraits(.isHeader)
                        Label("\(category.goals.filter { $0.isReached(in: snapshot) }.count) / \(category.goals.count)", systemImage: category.symbol)
                            .font(Theme.Typeface.labelStrong)
                            .foregroundStyle(Theme.secondary)
                    }
                    VStack(spacing: 0) {
                        ForEach(category.goals) { goal in
                            GoalTimelineRow(goal: goal, progress: goal.progress(in: snapshot),
                                            currencyCode: model.profile.currencyCode,
                                            isLast: goal.id == category.goals.last?.id)
                        }
                    }
                    .card()
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.background, for: .navigationBar)
        .toolbarBackgroundVisibility(.visible, for: .navigationBar)
    }
}
