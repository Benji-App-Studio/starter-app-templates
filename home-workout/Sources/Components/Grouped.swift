import SwiftUI

/// Rows in one rounded surface with inset hairlines between them, like a Settings section.
/// Used for the limitation switches, the trial switch, the Health switch and the rounds list.
struct GroupedRows<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { rows in
                ForEach(rows.indices, id: \.self) { index in
                    rows[index]
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xxs)
                    if index < rows.count - 1 {
                        Rectangle()
                            .fill(Theme.hairline)
                            .frame(height: 1 / 3)
                            .padding(.leading, Theme.Spacing.md)
                    }
                }
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
        .background(Theme.grouped, in: .rect(cornerRadius: Theme.Radius.group))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.group).strokeBorder(Theme.hairline)
        }
    }
}
