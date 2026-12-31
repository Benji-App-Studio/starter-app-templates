import SwiftUI

struct DailyGoalSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model
    /// Fits the header and the rows at the default size and grows with Dynamic Type.
    @ScaledMetric(relativeTo: .body) private var rowHeight: CGFloat = 62

    var body: some View {
        @Bindable var model = model
        VStack(spacing: Theme.Spacing.sm) {
            SheetHeader(title: "Daily goal") { dismiss() }
            ScrollView { GoalOptions(goal: $model.dailyGoal) }
                .scrollBounceBehavior(.basedOnSize)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.xs)
        .background(Theme.surface)
        .presentationDetents([.height(90 + rowHeight * 5), .large])
        .presentationCornerRadius(Theme.Radius.tray)
    }
}
