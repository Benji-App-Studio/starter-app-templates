import SwiftUI

struct AlgorithmSheet: View {
    @Environment(\.dismiss) private var dismiss
    let deck: Deck

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            SheetHeader(title: "Choose learning algorithm") { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    AlgorithmList(deck: deck) { dismiss() }
                    Text("Every preset uses the SM-2 method on your phone: answer \"Got it\" and the gap before the next review grows; \"Not quite\" brings the card back soon. A new preset applies from each card's next answer.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .padding(.horizontal, Theme.Spacing.xxs)
                }
                .padding(.vertical, Theme.Spacing.xs)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.xs)
        .background(Theme.surface)
        .proSheet(\.proOverSheet)
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.tray)
    }
}
