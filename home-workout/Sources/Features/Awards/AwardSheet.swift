import SwiftUI

/// One award, large: the date and a card to share, or how far you are.
struct AwardSheet: View {
    let award: Award
    let earnedAt: Date?
    let count: Int
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                AwardBadge(award: award, isEarned: earnedAt != nil)
                    .artHeight(180)
                VStack(spacing: Theme.Spacing.xs) {
                    Text(award.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(award.detail)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                if let earnedAt {
                    Text("Earned \(earnedAt.formatted(date: .long, time: .omitted))")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.done)
                        .multilineTextAlignment(.center)
                    ShareCardButton(card: ShareCard(award: award))
                } else {
                    VStack(spacing: Theme.Spacing.xs) {
                        ProgressBar(value: Double(count) / Double(award.goal))
                        Text(award.progressText(count))
                            .font(Theme.Typeface.callout.monospacedDigit())
                            .foregroundStyle(Theme.secondary)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
        }
        .scrollBounceBehavior(.basedOnSize)
        .overlay(alignment: .topTrailing) {
            CloseButton { dismiss() }
                .padding(Theme.Spacing.sm)
        }
        .background(Theme.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
