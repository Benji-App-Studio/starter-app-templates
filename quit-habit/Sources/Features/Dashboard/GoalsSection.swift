import SwiftUI

/// "My goals": the next goal, then the nine categories.
struct GoalsSection: View {
    @Environment(AppModel.self) private var model
    let snapshot: ProgressSnapshot
    let hasQuit: Bool
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: 3)

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionTitle(title: "My goals")
            if let goal = GoalBook.next(in: snapshot) {
                NextGoalCard(goal: goal, progress: goal.progress(in: snapshot), currencyCode: model.profile.currencyCode)
            }
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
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
