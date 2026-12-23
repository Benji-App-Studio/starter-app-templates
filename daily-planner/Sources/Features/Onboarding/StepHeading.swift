import SwiftUI

/// The title with its highlighted word and the line under it.
struct StepHeading: View {
    let before: String
    let highlight: String
    var after: String = ""
    let subtitle: String
    var titleColor: Color = Theme.ink
    var subtitleColor: Color = Theme.secondary

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HighlightTitle(before: before, highlight: highlight, after: after, color: titleColor)
            Text(subtitle)
                .font(Theme.Typeface.callout)
                .foregroundStyle(subtitleColor)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
