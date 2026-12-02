import SwiftUI

/// An empty ledger line that is itself the action: "+ Add today's first expense ..... $91 to spend".
/// Empty places on a page print one of these where the entry will go, so a blank month still shows
/// where things are written instead of a centred placeholder.
struct AddLine: View {
    let title: String
    var detail: String?
    var symbol = "plus"
    /// False when the detail repeats a figure VoiceOver has already read on the page.
    var speaksDetail = true
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                Image(systemName: symbol)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.leadingColumn)
                    .accessibilityHidden(true)
                if dynamicTypeSize.isAccessibilitySize {
                    stacked
                } else {
                    // The title is never cut: when title, leader and detail do not fit on one line,
                    // the detail moves under the title.
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                            titleText
                                .fixedSize()
                            if detail != nil {
                                DottedLeader()
                                    .alignmentGuide(.firstTextBaseline) { dimensions in dimensions[.bottom] }
                                detailText
                                    .fixedSize()
                            } else {
                                Spacer(minLength: 0)
                            }
                        }
                        stacked
                    }
                }
            }
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(RowPressStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(speaksDetail ? [title, detail].compactMap(\.self).joined(separator: ", ") : title)
        .accessibilityAddTraits(.isButton)
    }

    private var stacked: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            titleText
            detailText
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var titleText: some View {
        Text(title)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.accent)
    }

    @ViewBuilder private var detailText: some View {
        if let detail {
            Text(detail)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
        }
    }
}
