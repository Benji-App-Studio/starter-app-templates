import SwiftUI

/// A section's heading in the journal's serif, sentence case, with an optional quiet detail (a
/// count) on the right in the interface's own type.
struct SectionLabel: View {
    let title: String
    var detail: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
            Spacer(minLength: Theme.Spacing.xs)
            if let detail {
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
