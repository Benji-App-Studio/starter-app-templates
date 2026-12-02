import SwiftUI

/// A quiet line above the tab bar after a day is removed: which day went, and Undo.
struct UndoRemoveBar: View {
    let day: String
    let onUndo: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text("Removed \(DayKey.relative(day))")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            TextLink(title: "Undo", action: onUndo)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.accent)
                .accessibilityLabel("Undo remove")
        }
        .padding(.leading, Theme.Spacing.md)
        .padding(.trailing, Theme.Spacing.xs)
        .background(Theme.lifted, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Size.hairline)
        }
        .accessibilityElement(children: .contain)
    }
}
