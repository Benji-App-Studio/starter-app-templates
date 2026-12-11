import SwiftUI

/// A number with an icon above and a label below: minutes, pages, leaves.
struct MetricColumn: View {
    let symbol: String
    let value: String
    let label: String
    var tint: ThemeColor = Theme.accent

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(tint)
                .frame(height: Theme.Size.icon + Theme.Spacing.xxs)
            Text(value)
                .font(Theme.Typeface.stat)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(value) \(label)")
    }
}
