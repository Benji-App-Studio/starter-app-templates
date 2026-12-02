import SwiftUI

/// The quiet card on Today while habits have reminder times but reminders are off: the onboarding
/// plan promised a nudge, so this is where the person can say yes. "Turn on" goes through the
/// pre-prompt; the close button hides the card for good (Settings keeps the switch).
struct ReminderNudge: View {
    let time: String
    let onTurnOn: () -> Void
    let onHide: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            IconSocket(symbol: "bell.fill")
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Reminders are off")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                Text("Turn them on to get a nudge at \(time).")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Turn on", action: onTurnOn)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                    .buttonStyle(PressStyle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button("Hide", systemImage: "xmark", action: onHide)
                .labelStyle(.iconOnly)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
                .buttonStyle(PressStyle())
                .accessibilityLabel("Hide reminder suggestion")
        }
        .padding(.leading, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .key()
    }
}
