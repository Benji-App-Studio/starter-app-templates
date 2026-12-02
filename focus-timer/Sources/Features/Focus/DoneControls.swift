import SwiftUI

/// After a session is saved: what went into History and the offer of a break.
struct DoneControls: View {
    @Environment(FocusTimer.self) private var timer
    let label: String
    let minutes: Int
    let breakMinutes: Int

    private var note: String {
        timer.lastSaveFailed
            ? "Finished, but \(label) could not be saved yet. It saves with your next session; if this keeps happening, free up some storage."
            : "\(TimeFormat.minutes(minutes)) of \(label) is in your history."
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text(note)
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(timer.lastSaveFailed ? Theme.destructive : Theme.secondary)
                .multilineTextAlignment(.center)
            AdaptiveStack(columnAlignment: .center) {
                PrimaryButton(
                    title: "Start \(breakMinutes) min break",
                    systemImage: "cup.and.saucer",
                    tint: Theme.breakTone,
                    onTint: Theme.onBreak,
                    action: startBreak
                )
                QuietButton(title: "Skip", action: timer.stop)
            }
        }
    }

    private func startBreak() {
        Task { await timer.startBreak() }
    }
}
