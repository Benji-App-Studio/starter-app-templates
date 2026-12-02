import SwiftUI

/// "8 reminders", "Reminders off" or, when iOS blocks notifications, "Notifications off", in a quiet
/// capsule; opens the reminder settings.
struct ReminderChip: View {
    let isOn: Bool
    let isBlocked: Bool
    let count: Int
    let action: () -> Void

    private var title: String {
        if isOn && isBlocked { return "Notifications off" }
        guard isOn else { return "Reminders off" }
        return count == 1 ? "1 reminder" : "\(count) reminders"
    }

    private var isActive: Bool { isOn && !isBlocked }

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: isActive ? "bell" : "bell.slash")
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(isActive ? Theme.accentInk : Theme.secondary)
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
