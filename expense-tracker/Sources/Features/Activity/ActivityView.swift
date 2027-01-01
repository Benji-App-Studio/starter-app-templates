import SwiftData
import SwiftUI

/// Every entry of the period on a card for each day. A calendar narrows it to one day, and the search
/// goes through everything that was ever written down.
struct ActivityView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: Entry.newestFirst) private var entries: [Entry]
    @State private var offset = 0
    @State private var showsCalendar = false
    @State private var showsFilter = false
    @State private var searches = false
    @State private var query = ""
    @State private var filter = EntryFilter()
    @State private var day: Date?
    @FocusState private var typing: Bool

    /// A calendar of one day or of a whole year says nothing.
    private var allowsCalendar: Bool { model.frequency != .year && model.frequency != .day }
    private var trimmed: String { query.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        let period = model.period(offset: offset)
        let inPeriod = entries.filter { period.contains($0.date) }
        let shown = shown(inPeriod)
        let days = Dictionary(grouping: shown) { Calendar.current.startOfDay(for: $0.date) }.sorted { $0.key > $1.key }
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                if searches { searchBar } else {
                    PeriodHeader(offset: $offset) {
                        IconButton(symbol: "magnifyingglass", label: "Search") { setSearch(true) }
                    }
                    controls
                    if showsCalendar, allowsCalendar {
                        CalendarGrid(period: period, entries: inPeriod, selected: $day)
                            .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                    }
                }
                if searches, !trimmed.isEmpty, !shown.isEmpty { Text(found(shown)).font(Theme.Typeface.callout).foregroundStyle(Theme.secondary) }
                if days.isEmpty {
                    empty(hasAny: !inPeriod.isEmpty)
                }
                LazyVStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    ForEach(days, id: \.key) { group in
                        DayCard(day: group.key, entries: group.value, showsMonth: searches)
                            .transition(Motion.row(reduceMotion: reduceMotion))
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Size.tabClearance)
        }
        .scrollIndicators(.hidden)
        .scrollEdgeEffectHidden(true, for: .top)
        .scrollDismissesKeyboard(.immediately)
        .clockGround()
        .paperBackground()
        .onChange(of: offset) { day = nil }
        .onChange(of: model.frequency) { offset = 0; day = nil }
        .onChange(of: model.dataGeneration) { offset = 0; day = nil; filter = EntryFilter() }
        .sheet(isPresented: $showsFilter) { FilterSheet(filter: $filter) }
    }

    private func shown(_ inPeriod: [Entry]) -> [Entry] {
        if searches {
            guard !trimmed.isEmpty else { return [] }
            return entries.filter { entry in
                entry.title.localizedStandardContains(trimmed) || (entry.category?.name.localizedStandardContains(trimmed) ?? false)
                    || (entry.account?.name.localizedStandardContains(trimmed) ?? false)
            }
        }
        return inPeriod.filter { entry in
            filter.matches(entry) && (day.map { Calendar.current.isDate(entry.date, inSameDayAs: $0) } ?? true)
        }
    }

    private var searchBar: some View {
        HStack(spacing: Theme.Spacing.xs) {
            SearchField(prompt: "Search every entry", text: $query, focus: $typing)
            Button("Cancel") { setSearch(false) }
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.accentInk)
                .frame(minHeight: Theme.Size.hit)
                .fixedSize()
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.top, Theme.Spacing.sm)
    }

    private var controls: some View {
        HStack(spacing: Theme.Spacing.xs) {
            if allowsCalendar {
                Chip(title: "Calendar", symbol: "calendar", isSelected: showsCalendar) {
                    withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) {
                        showsCalendar.toggle()
                        if !showsCalendar { day = nil }
                    }
                }
            }
            Chip(title: filter.isActive ? "Filter, \(filter.count)" : "Filter", symbol: "line.3.horizontal.decrease", isSelected: filter.isActive) {
                showsFilter = true
            }
            if filter.isActive {
                Chip(title: "Clear", symbol: "xmark", isSelected: false) {
                    withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { filter = EntryFilter() }
                }
            }
            Spacer(minLength: 0)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.top, -Theme.Spacing.xs)
    }

    private func found(_ shown: [Entry]) -> String {
        let spent = shown.reduce(0.0) { $1.kind == .expense ? $0 + $1.amount : $0 }
        let count = shown.count == 1 ? "1 entry" : "\(shown.count) entries"
        return spent > 0 ? "\(count), \(model.money(spent)) spent" : count
    }

    private func setSearch(_ isOn: Bool) {
        withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { searches = isOn }
        if !isOn { query = "" }
        typing = isOn
    }

    @ViewBuilder
    private func empty(hasAny: Bool) -> some View {
        if searches {
            Text(trimmed.isEmpty ? "Type a name, a category or an account. The search looks at every month."
                 : "There is no entry with “\(trimmed)”.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .card()
        } else if filter.isActive, hasAny {
            Text("No entry fits this filter.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .card()
        } else {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                GroupTitle(day == nil ? "Nothing written down" : "Nothing on this day")
                WashButton(title: "Write the first entry", symbol: "plus") { model.entrySheet = .new(.expense) }
            }
            .card()
        }
    }
}
