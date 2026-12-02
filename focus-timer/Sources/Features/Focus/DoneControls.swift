import SwiftUI

/// After a session is saved: what went into History and the offer of a break.
struct DoneControls: View {
    @Environment(FocusTimer.self) private var timer
    let label: String
    let minutes: Int
    let breakMinutes: Int

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text("\(TimeFormat.minutes(minutes)) of \(label) is in your history.")
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            HStack(spacing: Theme.Spacing.sm) {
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
