import SwiftUI

/// "What did you eat today?": pick a meal to log first, or start with an empty day.
struct FirstMealView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            Text("Let's log your first meal")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .padding(.top, Theme.Spacing.xxl)
            VStack(spacing: Theme.Spacing.sm) {
                ForEach([Meal.breakfast, .lunch, .dinner]) { meal in
                    Button {
                        model.pendingMeal = meal
                        model.funnel = .app
                    } label: {
                        HStack(spacing: Theme.Spacing.md) {
                            Art("meal-\(meal.rawValue)", height: Theme.Size.mealIcon)
                                .frame(width: Theme.Size.mealIcon)
                            Text(meal.label)
                                .font(Theme.Typeface.bodyBold)
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(Theme.accent)
                        }
                        .padding(Theme.Spacing.sm)
                        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Log \(meal.label)")
                }
            }
            Spacer()
            Art("berry-think", height: 140)
                .frame(maxWidth: .infinity, alignment: .trailing)
            Button("I haven't eaten yet today") { model.funnel = .app }
                .buttonStyle(.primary)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
        .background(Theme.paper.ignoresSafeArea())
    }
}
