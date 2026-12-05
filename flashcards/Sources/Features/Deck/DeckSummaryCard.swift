import SwiftUI

/// "N cards for today", the three status counts and the study button.
struct DeckSummaryCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let deck: Deck
    let onStudy: () -> Void
    let onPractice: () -> Void

    var body: some View {
        let today = deck.cardsForToday().count
        // Accessibility text sizes stack the counts so their labels are not cut off.
        let tiles = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
        VStack(spacing: Theme.Spacing.md) {
            VStack(spacing: 0) {
                Text("\(today)")
                    .font(Theme.Typeface.number)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text(today == 1 ? "card for today" : "cards for today")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .accessibilityElement(children: .combine)

            tiles {
                ForEach(LearningStatus.allCases) { status in
                    VStack(spacing: 2) {
                        Text("\(deck.count(status))")
                            .font(Theme.Typeface.headline)
                            .monospacedDigit()
                            .foregroundStyle(status.color)
                            .contentTransition(.numericText())
                        Text(status.title(for: deck.algorithm))
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
                    .accessibilityElement(children: .combine)
                }
            }

            if today > 0 {
                PrimaryButton(title: "Study cards", action: onStudy)
            } else if !deck.activeCards.isEmpty {
                PrimaryButton(title: "Practice all cards", action: onPractice)
                Text("You're done for today. Practicing early still updates each card's schedule.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            } else {
                PrimaryButton(title: "Study cards", isEnabled: false) {}
            }
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
