import SwiftUI

/// One answer on the quiz summary; tapping it asks that question again.
struct SummaryCard: View {
    let label: String
    let value: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Image(systemName: symbol)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.accent)
                Spacer(minLength: 0)
                Text(label)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Text(value)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(Theme.Scale.line)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: 116, alignment: .leading)
            .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay(alignment: .topTrailing) {
                Image(systemName: "pencil")
                    .font(Theme.Typeface.caption.weight(.bold))
                    .foregroundStyle(Theme.muted)
                    .padding(Theme.Spacing.sm)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(label): \(value)")
        .accessibilityHint("Change")
    }
}
