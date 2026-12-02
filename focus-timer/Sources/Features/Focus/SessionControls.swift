import SwiftUI

/// During a session: one quiet line, Pause or Resume as the only strong control, and End beside it.
struct SessionControls: View {
    @Environment(FocusTimer.self) private var timer
    let active: ActivePhase
    let note: String
    let isPaused: Bool
    @State private var confirmsEnd = false

    private var tint: Color { active.phase == .focus ? Theme.accent : Theme.breakTone }
    private var onTint: Color { active.phase == .focus ? Theme.onAccent : Theme.onBreak }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text(note)
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
                .multilineTextAlignment(.center)
                .lineLimit(2)
            HStack(spacing: Theme.Spacing.sm) {
                PrimaryButton(
                    title: isPaused ? "Resume" : "Pause",
                    systemImage: isPaused ? "play.fill" : "pause.fill",
                    tint: tint,
                    onTint: onTint,
                    action: togglePause
                )
                QuietButton(title: active.phase == .focus ? "End" : "Skip break", action: end)
                    .confirmationDialog("End this session?", isPresented: $confirmsEnd, titleVisibility: .visible) {
                        Button("End session", role: .destructive, action: timer.stop)
                        Button("Keep going", role: .cancel) {}
                    } message: {
                        Text("Only finished sessions count toward your day.")
                    }
            }
        }
    }

    private func togglePause() {
        if isPaused {
            Task { await timer.resume() }
        } else {
            timer.pause()
        }
    }

    private func end() {
        if active.phase == .rest {
            timer.stop()
        } else {
            confirmsEnd = true
        }
    }
}
