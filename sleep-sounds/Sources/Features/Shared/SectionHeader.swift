import SwiftUI

/// A section title with an optional trailing action, e.g. "Made for tonight · See all".
/// At the largest text sizes the action moves under the title instead of squeezing it.
struct SectionHeader: View {
    let title: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                // One line here, so a title that would wrap picks the stacked layout instead.
                titleText
                    .lineLimit(1)
                    .fixedSize()
                Spacer(minLength: Theme.Spacing.xs)
                actionButton
            }
            VStack(alignment: .leading, spacing: 0) {
                titleText
                actionButton
            }
        }
    }

    private var titleText: some View {
        Text(title)
            .font(Theme.Typeface.cardTitle)
            .foregroundStyle(Theme.ink)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private var actionButton: some View {
        if let actionTitle, let action {
            Button(actionTitle, action: action)
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.accent)
                .lineLimit(1)
                .fixedSize()
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
                .buttonStyle(PressStyle())
        }
    }
}
