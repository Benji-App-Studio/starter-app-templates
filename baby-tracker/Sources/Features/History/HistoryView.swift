import SwiftData
import SwiftUI

/// A week strip, then the chosen day's totals and timeline, or the whole week as a 24-hour grid.
struct HistoryView: View {
    let profile: Profile
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Query private var all: [LogEntry]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(profile: Profile) {
        self.profile = profile
        let id = profile.id
        _all = Query(filter: #Predicate { $0.profileID == id }, sort: \.start)
    }

    private var entries: [LogEntry] {
        let cards = model.visibleCards(parent: profile.isParent).filter { !navigator.hiddenCards.contains($0) }
        let kinds = Set(cards.flatMap(\.kinds)).intersection(model.activities.map(\.kind))
        return all.filter { kinds.contains($0.kind) }
    }

    var body: some View {
        @Bindable var navigator = navigator
        let list = entries
        let week = WeekStrip.week(containing: navigator.day)
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                WeekStrip(selection: $navigator.day, today: model.today, marked: marked(in: week, list), alignsToGrid: navigator.showsWeekGrid)
                ZStack(alignment: .top) {
                    if navigator.showsWeekGrid {
                        TimePages(value: week.first ?? navigator.day) { first in
                            WeekGrid(days: WeekStrip.week(containing: first), entries: list) { navigator.edit($0) }
                        }
                        .transition(TimeSlide(forward: true))
                    } else {
                        TimePages(value: navigator.day) { day in
                            DayDetail(day: day, entries: DayStats.on(day, list), hasHistory: !all.isEmpty) { navigator.edit($0) }
                        }
                        .transition(TimeSlide(forward: false))
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .animation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion), value: navigator.showsWeekGrid)
            .animation(Motion.card, value: navigator.hiddenCards)
        }
        .background(Theme.background)
        .sensoryFeedback(.selection, trigger: navigator.day)
        .onChange(of: profile.id) { navigator.hiddenCards = [] }
    }

    private func marked(in week: [Date], _ list: [LogEntry]) -> Set<Date> {
        Set(week.filter { day in
            let span = DayStats.span(of: day)
            return list.contains { $0.falls(in: span) }
        })
    }
}
