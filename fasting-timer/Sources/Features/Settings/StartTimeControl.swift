import SwiftUI

/// "Usual start time" moved in 30-minute steps; the daily reminder follows it.
struct StartTimeControl: View {
    @Environment(FastingPreferences.self) private var preferences

    private static let step = 30

    var body: some View {
        let time = FastCalendar.time(hour: preferences.startHour, minute: preferences.startMinute)
        LabeledContent("Usual start time") {
            HStack(spacing: 0) {
                StepButton(title: "Earlier by 30 minutes", symbol: "minus", action: earlier)
                StartTimeValue(time: time)
                StepButton(title: "Later by 30 minutes", symbol: "plus", action: later)
            }
        }
        .sensoryFeedback(.selection, trigger: preferences.startHour * 60 + preferences.startMinute)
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
