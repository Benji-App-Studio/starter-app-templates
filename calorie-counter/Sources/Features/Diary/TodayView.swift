import SwiftUI

/// The Today tab: today's label, with past days of the week one tap away.
struct TodayView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var path: [DayRoute] = []
    /// Refreshed when the app comes back, so a log after midnight lands on the new day.
    @State private var today = DayKey.today

    var body: some View {
        NavigationStack(path: $path) {
            DayLabel(day: today, isToday: true) { day in
                path.append(DayRoute(day: day))
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DayRoute.self) { route in
                DayDetailView(day: route.day)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { today = DayKey.today }
        }
    }
}
