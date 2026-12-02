import SwiftUI

/// The big streak number with its flame, the hero of Progress and the habit screen.
struct HeroNumber: View {
    let value: Int
    let label: String
    let caption: String

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Text(value, format: .number)
                    .font(Theme.Typeface.numeral)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText(value: Double(value)))
                Image(systemName: "flame.fill")
                    .font(.title)
                    .foregroundStyle(value > 0 ? Theme.streak : Theme.track)
                    .accessibilityHidden(true)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Text(label)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            Text(caption)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
    }
}
