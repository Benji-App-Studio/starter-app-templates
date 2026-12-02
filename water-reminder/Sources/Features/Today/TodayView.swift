import SwiftUI

/// Today's glass and log. Holds the current day so the log rolls over at midnight: the day is read
/// again when the app comes back to the front and after every pour.
struct TodayView: View {
    let onShowReminders: () -> Void

    @Environment(DrinkLog.self) private var log
    @Environment(\.scenePhase) private var scenePhase
    @State private var today = DayKey.key()

    var body: some View {
        TodayContent(day: today, onShowReminders: onShowReminders)
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { today = DayKey.key() }
            }
            .onChange(of: log.lastPour) {
                today = DayKey.key()
            }
    }
}
