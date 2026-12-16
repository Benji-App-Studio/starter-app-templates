import SwiftUI

/// "30 Oct 2025" centred between two dashed rules, above each day of the journal feed.
struct DayDivider: View {
    let day: Date

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            rule
            Text(day.formatted(.dateTime.day().month(.abbreviated).year()))
                .font(Theme.Typeface.captionBold)
                .foregroundStyle(Theme.secondary.opacity(0.7))
                .fixedSize()
                .accessibilityAddTraits(.isHeader)
            rule
        }
        .padding(.vertical, Theme.Spacing.xxs)
    }

    private var rule: some View {
        Line()
            .stroke(Theme.hairline, style: StrokeStyle(lineWidth: Theme.Size.hairline, dash: [4, 4]))
            .frame(height: Theme.Size.hairline)
            .accessibilityHidden(true)
    }
}
