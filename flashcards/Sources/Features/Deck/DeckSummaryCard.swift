import SwiftUI

/// "N cards for today", the three status counts side by side, and the study button.
struct DeckSummaryCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .headline) private var dot: CGFloat = 8
    let deck: Deck
    let onStudy: () -> Void
    let onPractice: () -> Void

    var body: some View {
        let today = deck.cardsForToday().count
        // Accessibility text sizes stack the counts so their labels are not cut off.
        let stats = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: 0))
        VStack(spacing: Theme.Spacing.lg) {
            VStack(spacing: 0) {
                Text("\(today)")
                    .font(Theme.Typeface.number)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text(today == 1 ? "card for today" : "cards for today")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
            }
            .accessibilityElement(children: .combine)

            stats {
                ForEach(Array(LearningStatus.allCases.enumerated()), id: \.element) { index, status in
                    if index > 0 && !typeSize.isAccessibilitySize {
                        Rectangle().fill(Theme.hairline).frame(width: 1, height: 32)
                    }
                    VStack(spacing: 2) {
                        HStack(spacing: Theme.Spacing.xxs) {
                            Circle().fill(status.color).frame(width: dot, height: dot)
                            Text("\(deck.count(status))")
                                .font(Theme.Typeface.headline)
                                .monospacedDigit()
                                .foregroundStyle(Theme.ink)
                                .contentTransition(.numericText())
                        }
                        Text(status.title(for: deck.algorithm))
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .combine)
                }
            }

            VStack(spacing: Theme.Spacing.xs) {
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
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
