import SwiftUI

/// The line under the play button: Undo right after a clear, otherwise why the mix is paused or
/// could not start. Empty when there is nothing to say.
struct MixNotice: View {
    @Environment(Mixer.self) private var mixer

    var body: some View {
        Group {
            if mixer.cleared != nil {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Theme.Spacing.sm) { clearedLabel; Spacer(minLength: 0); undoButton }
                    VStack(alignment: .leading, spacing: 0) { clearedLabel; undoButton }
                }
            } else if let note = mixer.note {
                Label(note.message, systemImage: note.symbol)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(minHeight: Theme.Size.tapTarget)
            }
        }
        .transition(.opacity)
        .animation(Motion.step, value: mixer.cleared)
        .animation(Motion.step, value: mixer.note)
    }

    private var clearedLabel: some View {
        Label("Mix cleared", systemImage: "trash")
            .font(Theme.Typeface.callout)
            .foregroundStyle(Theme.secondary)
    }

    private var undoButton: some View {
        Button("Undo", action: mixer.undoClear)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.accent)
            .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
            .buttonStyle(PressStyle())
            .accessibilityHint("Puts the cleared sounds back")
    }
}
