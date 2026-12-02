import SwiftUI

/// "Usual start time" moved in 30-minute steps; the plan dial and the daily reminder follow it.
struct StartTimeControl: View {
    @Environment(FastingPreferences.self) private var preferences

    private static let step = 30

    var body: some View {
        let time = FastCalendar.time(hour: preferences.startHour, minute: preferences.startMinute)
        HStack(spacing: Theme.Spacing.sm) {
            SettingsIcon(symbol: "clock")
            Text("Usual start time")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 0) {
                StepButton(title: "Earlier by 30 minutes", symbol: "minus", action: earlier)
                StartTimeValue(time: time)
                StepButton(title: "Later by 30 minutes", symbol: "plus", action: later)
            }
        }
        .sensoryFeedback(.selection, trigger: preferences.startHour * 60 + preferences.startMinute)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Usual start time")
        .accessibilityValue(FastFormat.time(time))
        .accessibilityHint("Swipe up or down to move it by 30 minutes.")
        .accessibilityAdjustableAction(adjust)
    }

    private func adjust(_ direction: AccessibilityAdjustmentDirection) {
        switch direction {
        case .increment: later()
        case .decrement: earlier()
        @unknown default: break
        }
    }

    private func earlier() {
        shift(by: -Self.step)
    }

    private func later() {
        shift(by: Self.step)
    }

    private func shift(by minutes: Int) {
        let day = 24 * 60
        let total = ((preferences.startHour * 60 + preferences.startMinute + minutes) % day + day) % day
        Task { await FastActions.setStartTime(hour: total / 60, minute: total % 60, preferences: preferences) }
    }
}
