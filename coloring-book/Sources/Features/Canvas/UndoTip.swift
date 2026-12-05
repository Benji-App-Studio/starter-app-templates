import SwiftUI

/// A one-time card over the page that teaches the two-finger undo.
struct UndoTip: View {
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text("Undo with a tap")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.accent)
            Text("You can also tap the page with two fingers to undo your last action. Need it back? Tap with three fingers to redo.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button("Got it", action: onDismiss)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: 36)
                .background(Theme.accent, in: .capsule)
                .frame(minHeight: Theme.Size.tap)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: 300)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .shadow(color: .black.opacity(0.14), radius: 16, y: 6)
    }
}
