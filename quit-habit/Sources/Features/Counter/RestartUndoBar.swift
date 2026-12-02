import SwiftUI

/// Shown on the Counter screen for a few seconds after a restart: what happened, where the run went,
/// and Undo. Flat, above the tab bar, never raised like the two elevated panels.
struct RestartUndoBar: View {
    let onUndo: () -> Void
    @AccessibilityFocusState private var undoFocused: Bool

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.sm) {
                RestartUndoMessage()
                    .frame(maxWidth: .infinity, alignment: .leading)
                undoButton
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                RestartUndoMessage()
                undoButton
            }
        }
        .padding(.leading, Theme.Spacing.md)
        .padding(.trailing, Theme.Spacing.xs)
        .padding(.vertical, Theme.Spacing.xxs)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
        .task(moveFocusToUndo)
    }

    private var undoButton: some View {
        Button(action: onUndo) {
            Text("Undo")
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(Theme.accentInk)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Undo restart")
        .accessibilityFocused($undoFocused)
    }

    /// The slip sheet is still closing when the bar appears, so focus moves once it has gone.
    private func moveFocusToUndo() async {
        try? await Task.sleep(for: Motion.sheetSettle)
        undoFocused = true
    }
}
