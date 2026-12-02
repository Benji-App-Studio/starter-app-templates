import SwiftUI

/// A section's title in rounded semibold with a short detail on the right ("3 full", "4 of 7 days
/// on goal"); the detail moves under the title when both do not fit on one line. VoiceOver hears
/// both as one header.
struct SectionHeader: View {
    let title: String
    var detail: String?
    /// The detail is set in the accent's ink when it reports a goal reached; its words say so too.
    var detailIsAccent = false

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                titleText
                Spacer(minLength: Theme.Spacing.xs)
                detailText
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                titleText
                detailText
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var titleText: some View {
        Text(title)
            .font(Theme.Typeface.section)
            .foregroundStyle(Theme.ink)
    }

    private var detailText: some View {
        Text(detail ?? "")
            .font(Theme.Typeface.subheadline.weight(detailIsAccent ? .semibold : .regular))
            .monospacedDigit()
            .foregroundStyle(detailIsAccent ? Theme.accentInk : Theme.secondary)
            .contentTransition(.opacity)
    }
}
