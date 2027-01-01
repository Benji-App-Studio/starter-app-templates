import SwiftUI

/// A titled group of rows on one piece of paper, with a line between the rows.
struct SettingsGroup<Content: View>: View {
    let title: String
    var footer: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.name)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                Group(subviews: content) { rows in
                    ForEach(rows) { row in
                        row
                            .padding(.vertical, 2)
                            .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                            .overlay(alignment: .top) {
                                if row.id != rows.first?.id { Theme.hairline.frame(height: 1) }
                            }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .background(Theme.paper, in: .rect(cornerRadius: Theme.Radius.card))
            if let footer {
                Text(footer)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
    }
}

/// A row that does something when tapped.
struct SettingsButton: View {
    let title: String
    var color: Color = Theme.ink
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
