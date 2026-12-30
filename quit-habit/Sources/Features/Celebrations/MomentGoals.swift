import SwiftUI

/// The goals of one moment, each with its symbol. The longest list is nine: one for each category.
struct MomentGoals: View {
    @Environment(AppModel.self) private var model
    let goals: [Goal]
    private let limit = 4

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ForEach(goals.prefix(limit)) { goal in
                HStack(spacing: Theme.Spacing.sm) {
                    IconWell(symbol: goal.category.symbol, tint: goal.category.tint)
                    Text(goal.title(currencyCode: model.profile.currencyCode))
                        .font(Theme.Typeface.labelStrong)
                        .foregroundStyle(Theme.ink)
                }
            }
            if goals.count > limit {
                Text("and \(goals.count - limit) more")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .padding(.leading, Theme.Size.goalIcon + Theme.Spacing.sm)
            }
        }
        .card()
    }
}
