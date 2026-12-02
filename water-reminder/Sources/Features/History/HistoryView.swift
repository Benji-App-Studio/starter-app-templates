import SwiftUI

/// The last 30 days. Holds the current day so the window moves at midnight.
struct HistoryView: View {
    @Environment(DrinkLog.self) private var log
    @Environment(\.scenePhase) private var scenePhase
    @State private var today = DayKey.key()

    var body: some View {
        HistoryContent(today: today)
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { today = DayKey.key() }
            }
            .onChange(of: log.lastPour) {
                today = DayKey.key()
            }
    }
}
