import SwiftUI

/// A part of the editor: its name, its rows on paper, and a line that explains them.
struct EditorSection<Content: View>: View {
    let title: String
    var footer: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.name)
                .accessibilityAddTraits(.isHeader)
            content
                .font(Theme.Typeface.body)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(maxWidth: .infinity)
                .background(Theme.paper)
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
            if let footer {
                Text(footer)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .foregroundStyle(Theme.ink)
    }
}
