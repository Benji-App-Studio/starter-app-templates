import SwiftUI

/// "8 reminders" or "Reminders off" in a quiet capsule; opens the reminder settings.
struct ReminderChip: View {
    let isOn: Bool
    let count: Int
    let action: () -> Void

    private var title: String {
        guard isOn else { return "Reminders off" }
        return count == 1 ? "1 reminder" : "\(count) reminders"
    }

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: isOn ? "bell" : "bell.slash")
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(isOn ? Theme.accentInk : Theme.secondary)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xs)
                .overlay {
                    Capsule().strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
                }
                .frame(minHeight: Theme.Size.hit)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityHint("Opens reminder settings")
    }
}
