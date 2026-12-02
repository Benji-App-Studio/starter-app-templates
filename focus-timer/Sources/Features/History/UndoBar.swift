import SwiftUI

/// After a delete: what went, and Undo for a few seconds. A raised strip above the tab bar, the
/// same paper and hairline as the label field.
struct UndoBar: View {
    let deleted: DeletedSession
    let onUndo: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text("Deleted \(deleted.label), \(TimeFormat.minutes(deleted.minutes))")
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            TextAction(title: "Undo", systemImage: "arrow.uturn.backward", action: onUndo)
        }
        .padding(.leading, Theme.Spacing.md)
        .padding(.trailing, Theme.Spacing.xs)
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
    }
}
