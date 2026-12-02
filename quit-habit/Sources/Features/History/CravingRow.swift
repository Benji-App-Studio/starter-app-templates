import SwiftUI

struct CravingRow: View {
    let craving: Craving
    let isFirst: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(CravingTrigger.label(for: craving.trigger) ?? "Craving")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text(craving.createdAt, format: .dateTime.month(.abbreviated).day().hour().minute())
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if craving.breathingSeconds > 0 {
                Text("\(max(1, Int((Double(craving.breathingSeconds) / DurationParts.minute).rounded()))) min breathing")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.accent)
                    .monospacedDigit()
                    .lineLimit(1)
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .overlay(alignment: .top) {
            Rectangle().fill(Theme.hairline).frame(height: isFirst ? 0 : Theme.Stroke.hairline)
        }
        .accessibilityElement(children: .combine)
    }
}
