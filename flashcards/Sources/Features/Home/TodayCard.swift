import SwiftUI

/// The first thing on Home: today's real cards fanned out, how many there are, the goal as a row of
/// small cards, and the button that starts studying across all decks.
struct TodayCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: TodayPlan
    /// More new cards are waiting after today's goal.
    let hasMore: Bool
    let onStudy: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    fan
                    words
                }
            } else {
                HStack(alignment: .center, spacing: Theme.Spacing.sm) {
                    words
                    Spacer(minLength: 0)
                    fan
                }
            }
            GoalCards(studied: plan.studied, goal: plan.goal)
            if !plan.cards.isEmpty {
                PrimaryButton(title: plan.studied > 0 ? "Go on studying" : "Study now", look: .paper, action: onStudy)
            } else if hasMore {
                PrimaryButton(title: "Study a few more", look: .paper, action: onStudy)
            }
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.today, in: .rect(cornerRadius: Theme.Radius.flashcard))
        .foregroundStyle(.white)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(headline)
                .font(Theme.Typeface.statement)
                .lineSpacing(-4)
                .contentTransition(.numericText())
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(detail)
                .font(Theme.Typeface.callout)
                .foregroundStyle(.white.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var headline: String {
        let count = plan.cards.count
        if count > 0 { return count == 1 ? "1 card today" : "\(count) cards today" }
        return plan.studied > 0 ? "Done for today" : "Nothing due today"
    }

    private var detail: String {
        switch (plan.reviews.count, plan.new.count) {
        case (0, 0): plan.studied >= plan.goal ? "You reached your goal of \(plan.goal)." : "Your reviews come back when their day comes."
        case (0, _): "All of them new"
        case (_, 0): "All of them to review"
        case let (reviews, new): "\(reviews) to review, \(new) new"
        }
    }

    private var fan: some View {
        CardFan(cards: plan.cards.prefix(3).map(\.content))
            .frame(width: 122, height: 124)
            .dynamicTypeSize(...DynamicTypeSize.large)
            .accessibilityHidden(true)
    }
}
