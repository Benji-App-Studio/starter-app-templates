import SwiftUI

/// Explains the reminders before iOS asks. "Not now" moves on without the system prompt.
struct NotifyStep: View {
    let onDone: () -> Void
    @State private var asking = false

    var body: some View {
        StepScaffold {
            ArtPlate(name: "art-notify", height: Theme.Size.heroArt)
            StepHeader(title: "A nudge when it matters",
                       subtitle: "Hushday can ask how a medication worked a couple of hours after you take it, and remind you to close a record that is still open.")
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                bullet("pills", "How did it work? Two hours after a dose")
                bullet("clock.arrow.circlepath", "Still going? Every few hours while a record is open")
                bullet("iphone", "Made on this iPhone. Change them anytime in Profile")
            }
            .card()
        } footer: {
            PrimaryButton(title: "Yes, turn them on", isLoading: asking, action: allow)
            Button("Not now", action: onDone)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                .buttonStyle(PressStyle())
        }
    }

    private func bullet(_ symbol: String, _ text: String) -> some View {
        Label {
            Text(text)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: symbol)
                .foregroundStyle(Theme.accent)
        }
    }

    private func allow() {
        asking = true
        Task {
            _ = await Reminders.requestPermission()
            asking = false
            onDone()
        }
    }
}
