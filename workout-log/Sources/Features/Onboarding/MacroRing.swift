import SwiftUI

/// One ring of the daily recommendation: the number in the middle and its name under it.
struct MacroRing: View {
    let title: String
    let value: Int
    let unit: String
    let tint: Color

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ProgressRing(value: 1, tint: tint, lineWidth: Theme.Size.ringStrokeSmall) {
                VStack(spacing: 0) {
                    Text(value, format: .number)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Fit.number)
                    Text(unit)
                        .font(Theme.Typeface.axis)
                        .foregroundStyle(Theme.muted)
                }
                // Clear of the stroke, so a four-digit value like 2,750 scales down instead of touching it.
                .padding(Theme.Size.ringStrokeSmall + Theme.Spacing.xxs)
            }
            .frame(width: Theme.Size.ringSmall, height: Theme.Size.ringSmall)
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.number)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(value) \(unit)")
    }
}
