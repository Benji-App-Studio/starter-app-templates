import SwiftUI

/// "My goals": the nine categories.
struct GoalsSection: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let snapshot: ProgressSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionTitle(title: "My goals")
            // Three across; one per row at accessibility sizes so names are never cut.
            EvenGrid(columns: typeSize.isAccessibilitySize ? 1 : 3) {
                ForEach(GoalCategory.allCases) { category in
                    NavigationLink(value: category == .trophies ? DashboardRoute.trophies : .category(category)) {
                        GoalCategoryTile(category: category, reached: category.goals.filter { $0.isReached(in: snapshot) }.count)
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
    }
}
