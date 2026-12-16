import SwiftUI

/// One answer on the quiz page's summary: a translucent capsule with the answer on the left and its
/// line icon on the right. Tapping it asks that question again.
struct SummaryCard: View {
    let label: String
    let value: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Text(value)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.onQuiz)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.line)
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: symbol)
                    .font(Theme.Typeface.title2.weight(.regular))
                    .foregroundStyle(Theme.onQuiz)
            }
            .padding(.leading, Theme.Spacing.section - Theme.Spacing.xxs)
            .padding(.trailing, Theme.Spacing.xl)
            .frame(maxWidth: Theme.Size.summaryRowWidth, minHeight: Theme.Size.summaryRow)
            .background(Theme.quizRow, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(label): \(value)")
        .accessibilityHint("Change")
    }
}
