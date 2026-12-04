import SwiftUI

/// A group of settings: a small title, then its rows on one rounded card, split by hairlines that
/// start at the text column.
struct SettingsSection<Content: View>: View {
    var title: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            if let title {
                Text(title)
                    .font(Theme.Typeface.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                    .padding(.leading, Theme.Spacing.xs)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(alignment: .leading, spacing: 0) {
                Group(subviews: content) { rows in
                    ForEach(rows) { row in
                        row
                        if row.id != rows.last?.id {
                            Rectangle()
                                .fill(Theme.hairline)
                                .frame(height: Theme.Stroke.hairline)
                                .padding(.leading, Theme.Size.symbolColumn + Theme.Spacing.sm)
                                .accessibilityHidden(true)
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        }
    }
}
