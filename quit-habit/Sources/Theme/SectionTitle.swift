import SwiftUI

/// A section heading with an optional quiet accessory on the right ("12 so far").
struct SectionTitle: View {
    let title: String
    var accessory: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Theme.Spacing.sm)
            if let accessory {
                Text(accessory)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .monospacedDigit()
                    .lineLimit(1)
            }
        }
    }
}
