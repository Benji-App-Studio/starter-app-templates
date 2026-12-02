import SwiftUI

/// The count of markers reached set large, "of 10", and one line under it.
struct MilestonesHero: View {
    let reached: Int
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Text(reached, format: .number)
                    .font(Theme.Typeface.previewNumeral)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                Text("of \(Milestone.all.count) reached")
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
