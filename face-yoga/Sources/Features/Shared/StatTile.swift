import SwiftUI

/// A small titled tile with one value: Steps, Time, Points.
struct StatTile: View {
    let title: String
    let value: String
    let symbol: String
    let tint: Tint

    var body: some View {
        VStack(spacing: 0) {
            Text(title)
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(tint.ink)
                .padding(.vertical, Theme.Spacing.xxs + 2)
            HStack(spacing: Theme.Spacing.xxs) {
                Image(systemName: symbol).foregroundStyle(tint.ink).accessibilityHidden(true)
                Text(value)
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.small))
            .padding([.horizontal, .bottom], Theme.Spacing.xxs + 2)
        }
        .frame(maxWidth: .infinity)
        .background(tint.color, in: .rect(cornerRadius: Theme.Radius.row))
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(value)")
    }
}
