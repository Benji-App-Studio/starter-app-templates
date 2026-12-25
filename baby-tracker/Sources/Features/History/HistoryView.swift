import SwiftData
import SwiftUI

/// The profile header, a week strip, then the chosen day's summary and timeline or a 24-hour grid of the week.
struct HistoryView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \Baby.createdAt) private var babies: [Baby]
    @Query(sort: \LogEntry.start) private var all: [LogEntry]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var day = Calendar.current.startOfDay(for: .now)
    @State private var showsGrid = false
    @State private var showsFilters = false
    @State private var hidden: Set<CardKind> = []
    @State private var route: LogRoute?

    private var profile: Profile {
        Profile.resolve(model.selectedProfile, babies: babies, tracksPostpartum: model.tracksPostpartum)
    }

    private var cards: [CardKind] { model.visibleCards(parent: profile.isParent) }

    private var shown: Set<LogKind> {
        Set(cards.filter { !hidden.contains($0) }.flatMap(\.kinds)).intersection(model.activities.map(\.kind))
    }

    private var profileEntries: [LogEntry] {
        let id = profile.id
        return all.filter { $0.profileID == id }
    }

    private var entries: [LogEntry] {
        let kinds = shown
        return profileEntries.filter { kinds.contains($0.kind) }
    }

    private var dayEntries: [LogEntry] { DayStats.on(day, entries) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    TabProfileHeader(profile: profile, babies: babies) { buttons }
                    WeekStrip(selection: $day, marked: Set(entries.map { Calendar.current.startOfDay(for: $0.start) }), alignsToGrid: showsGrid)
                    Group {
                        if showsGrid {
                            WeekGrid(days: WeekStrip.week(containing: day), entries: entries) { route = .edit($0) }
                        } else {
                            DayDetail(day: day, entries: dayEntries, hasHistory: !profileEntries.isEmpty) { route = .edit($0) }
                        }
                    }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                    .id("\(showsGrid)-\(day.timeIntervalSince1970)-\(hidden.count)")
                }
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.step, value: showsGrid)
                .animation(Motion.step, value: day)
                .animation(Motion.step, value: hidden)
            }
            .background(Theme.background)
            .statusBarFill()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .sheet(item: $route) { LogSheet(draft: $0.draft) }
            .sheet(isPresented: $showsFilters) { HistoryFilterSheet(cards: cards, hidden: $hidden) }
            .sensoryFeedback(.selection, trigger: day)
            .sensoryFeedback(.selection, trigger: showsGrid)
            .onChange(of: profile.id) { hidden = [] }
        }
    }

    private var buttons: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Button { showsFilters = true } label: {
                HeaderBoxButton(symbol: "slider.vertical.3", badge: hidden.intersection(cards).count)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(hidden.isEmpty ? "Filters" : "Filters, \(hidden.count) hidden")
            Menu {
                Button(showsGrid ? "Show Day List" : "Show 24-Hour Grid", systemImage: showsGrid ? "list.bullet" : "calendar.day.timeline.left") {
                    showsGrid.toggle()
                }
                Button("Go to Today", systemImage: "calendar") {
                    day = Calendar.current.startOfDay(for: .now)
                }
                .disabled(Calendar.current.isDateInToday(day))
            } label: {
                HeaderBoxButton(symbol: "ellipsis")
            }
            .accessibilityLabel("More")
        }
    }
}
