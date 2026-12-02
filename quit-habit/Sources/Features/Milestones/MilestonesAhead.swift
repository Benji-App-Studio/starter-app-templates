import SwiftUI

/// Before the counter starts: the ten markers ahead set large, and one line under them.
struct MilestonesAhead: View {
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Text(Milestone.all.count, format: .number)
                    .font(Theme.Typeface.previewNumeral)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                Text("markers ahead")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.secondary)
            }
            .lineLimit(1)
            .minimumScaleFactor(Theme.Scale.figure)
            Text(message)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
