import SwiftUI

/// One line of what the person will keep. Shows a quiet dash until its question is answered.
struct PreviewLine: View {
    let symbol: String
    let title: String
    let value: String?

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(.footnote)
                .foregroundStyle(value == nil ? Theme.muted : Theme.accent)
                .frame(width: Theme.Size.symbol)
                .contentTransition(.symbolEffect(.replace))
                .accessibilityHidden(true)
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .contentTransition(.opacity)
            Spacer(minLength: Theme.Spacing.xs)
            Text(value ?? "–")
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(value == nil ? Theme.muted : Theme.ink)
                .monospacedDigit()
                .lineLimit(1)
                .contentTransition(.numericText())
        }
        .accessibilityElement(children: .combine)
    }
}
