import SwiftData
import SwiftUI

/// A week strip of days, the chosen day's summary and timeline, or a 24-hour grid of the whole week.
struct HistoryView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \Baby.createdAt) private var babies: [Baby]
    @Query(sort: \LogEntry.start) private var all: [LogEntry]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var day = Calendar.current.startOfDay(for: .now)
    @State private var showsGrid = false
    @State private var route: LogRoute?

    private var profile: Profile {
        Profile.resolve(model.selectedProfile, babies: babies, tracksPostpartum: model.tracksPostpartum)
    }

    private var tracked: Set<LogKind> { Set(model.activities.map(\.kind)) }

    private var entries: [LogEntry] {
        let id = profile.id
        return all.filter { $0.profileID == id && tracked.contains($0.kind) }
    }

    private var dayEntries: [LogEntry] { DayStats.on(day, entries) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    WeekStrip(selection: $day, marked: Set(entries.map { Calendar.current.startOfDay(for: $0.start) }))
                    Group {
                        if showsGrid {
                            WeekGrid(week: WeekStrip.week(containing: day), entries: entries) { route = .edit($0) }
                        } else {
                            DayDetail(day: day, entries: dayEntries) { route = .edit($0) }
                        }
                    }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                    .id("\(showsGrid)-\(day.timeIntervalSince1970)")
                }
                .padding(Theme.Spacing.gutter)
                .animation(Motion.step, value: showsGrid)
                .animation(Motion.step, value: day)
            }
            .background(Theme.background)
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(showsGrid ? "Show list" : "Show 24-hour grid", systemImage: showsGrid ? "list.bullet" : "square.grid.3x3") {
                        showsGrid.toggle()
                    }
                    .contentTransition(.symbolEffect(.replace))
                }
            }
            .sheet(item: $route) { LogSheet(draft: $0.draft) }
            .sensoryFeedback(.selection, trigger: day)
            .sensoryFeedback(.selection, trigger: showsGrid)
        }
    }
}
