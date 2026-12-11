import SwiftUI

/// Resume, Restart, How to play, Exit to home. Exiting saves nothing.
struct PauseMenu: View {
    let onResume: () -> Void
    let onRestart: () -> Void
    let onHowTo: () -> Void
    let onExit: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("Paused")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, Theme.Spacing.xs)
            PrimaryButton(title: "Resume", action: onResume)
                .accessibilityIdentifier("pause-resume")
            row("Restart", symbol: "arrow.counterclockwise", id: "pause-restart", action: onRestart)
            row("How to play", symbol: "questionmark.circle", id: "pause-howto", action: onHowTo)
            row("Exit to home", symbol: "house", id: "pause-exit", action: onExit)
            Text("Leaving now won't save this round.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .padding(Theme.Spacing.xl)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .padding(Theme.Spacing.gutter)
        // Game chrome over the board: capped like the HUD so every row fits on one screen.
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func row(_ title: String, symbol: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .frame(maxWidth: .infinity)
                .frame(minHeight: Theme.Size.primaryButton)
                .background(Theme.well, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier(id)
    }
}
