import SwiftUI

/// After a delete: what went, and Undo for a few seconds. A glass capsule floating above the
/// bottom edge, like the other controls on the night sky.
struct UndoBar: View {
    let deleted: DeletedFast
    let onUndo: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text("Fast deleted: \(FastFormat.duration(deleted.duration(at: .now))), \(FastFormat.day(deleted.startedAt, now: .now))")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: onUndo) {
                Label("Undo", systemImage: "arrow.uturn.backward")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
        }
        .padding(.leading, Theme.Spacing.lg)
        .padding(.trailing, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xxs)
        .glassEffect(.regular, in: .rect(cornerRadius: Theme.Radius.row))
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
    }
}
