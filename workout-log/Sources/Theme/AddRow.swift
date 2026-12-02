import SwiftUI

/// An empty slot that is its own action: a dashed row like an unfilled set, a plus cell, what to do
/// and what it leads to.
struct AddRow: View {
    let title: String
    var detail: String?
    var systemImage = "plus"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: systemImage)
                    .font(Theme.Icon.cell)
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .background(Theme.accentTint, in: .rect(cornerRadius: Theme.Radius.table))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text(title)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    if let detail {
                        Text(detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .lineLimit(2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.table)
                    .strokeBorder(Theme.blockQuiet, style: StrokeStyle(lineWidth: Theme.Line.hairline, dash: Theme.Line.dash))
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
