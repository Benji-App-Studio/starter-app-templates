import SwiftUI

/// One flip-clock tile of the offer countdown: lilac above, white below, a fine seam across the
/// middle, the unit written underneath.
struct CountdownTile: View {
    let value: Int
    let unit: String
    @ScaledMetric(relativeTo: .title) private var width: CGFloat = 56
    @ScaledMetric(relativeTo: .title) private var height: CGFloat = 58

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(value, format: .number.precision(.integerLength(2)))
                .font(Theme.Typeface.number)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(countsDown: true))
                .minimumScaleFactor(0.6)
                .frame(width: width, height: height)
                .background {
                    VStack(spacing: 0) {
                        Theme.lilac
                        Theme.hairline.frame(height: 1)
                        Theme.surface
                    }
                }
                .clipShape(.rect(cornerRadius: Theme.Spacing.xs))
                .overlay(RoundedRectangle(cornerRadius: Theme.Spacing.xs).strokeBorder(Theme.hairline, lineWidth: 2))
            Text(unit)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.body)
        }
        .accessibilityElement(children: .combine)
    }
}
