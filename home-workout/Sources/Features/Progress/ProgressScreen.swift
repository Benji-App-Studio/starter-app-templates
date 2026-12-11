import SwiftData
import SwiftUI

/// The third tab: the streak and hearts, the month, totals, and every workout. All of it is worked
/// out from the saved sessions each time.
struct ProgressScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \WorkoutSession.startedAt, order: .reverse) private var sessions: [WorkoutSession]
    @State private var showsRule = false

    var body: some View {
        let streak = Trainer(model: model, sessions: sessions).streak
        NavigationStack {
            List {
                Section {
                    StreakCard(streak: streak) { showsRule = true }
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                if sessions.isEmpty {
                    Section {
                        EmptyProgress(partner: model.partner) { model.tab = .today }
                            .listRowBackground(Color.clear)
                    }
                } else {
                    Section {
                        MonthCalendar(sessions: sessions, workoutDays: model.workoutDays, missed: streak.missedThisMonth)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                    Section {
                        Totals(sessions: sessions)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                    Section("History") {
                        ForEach(sessions) { session in
                            SessionRow(session: session)
                        }
                        .onDelete { offsets in
                            for index in offsets { context.delete(sessions[index]) }
                            try? context.save()
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Progress")
            .sheet(isPresented: $showsRule) { HeartsRuleSheet() }
        }
    }
}
