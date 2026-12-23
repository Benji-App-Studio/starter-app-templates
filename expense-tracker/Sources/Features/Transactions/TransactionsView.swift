import SwiftData
import SwiftUI

/// Every transaction in the period, grouped by day under a watercolour day badge and the weekday in
/// script. The bar holds the calendar toggle, the period navigator, filters and search.
struct TransactionsView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \Entry.date, order: .reverse) private var entries: [Entry]
    @State private var offset = 0
    @State private var sheet: EntrySheet?
    @State private var showsCalendar = false
    @State private var showsFilter = false
    @State private var searching = false
    @State private var query = ""
    @State private var filter = EntryFilter()
    @State private var selectedDay: Date?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var period: Period { model.period().shifted(by: offset, rules: model.rules) }

    /// The calendar grid only makes sense for periods up to a month.
    private var allowsCalendar: Bool { model.frequency != .year && model.frequency != .day }

    var body: some View {
        let period = period
        let inPeriod = entries.filter { period.contains($0.date) }
        let shown = inPeriod.filter { entry in
            filter.matches(entry)
                && (query.isEmpty || entry.title.localizedStandardContains(query) || (entry.category?.name.localizedStandardContains(query) ?? false))
                && (selectedDay.map { Calendar.current.isDate(entry.date, inSameDayAs: $0) } ?? true)
        }
        let days = Dictionary(grouping: shown) { Calendar.current.startOfDay(for: $0.date) }
            .sorted { $0.key > $1.key }

        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    if showsCalendar, allowsCalendar {
                        CalendarGrid(period: period, entries: inPeriod, selected: $selectedDay)
                    }
                    if days.isEmpty {
                        EmptyLineCard(text: emptyText(hasAny: !inPeriod.isEmpty), color: Theme.ink) { sheet = .new(.expense) }
                    }
                    ForEach(Array(days.enumerated()), id: \.element.key) { index, group in
                        if index == 0 || !Calendar.current.isDate(group.key, equalTo: days[index - 1].key, toGranularity: .month) {
                            NavTitle(monthTitle(group.key))
                                .frame(maxWidth: .infinity)
                                .padding(.top, index == 0 ? 0 : Theme.Spacing.xs)
                        }
                        DayGroup(day: group.key, entries: group.value) { sheet = .edit($0) }
                            .transition(Motion.rowTransition(reduceMotion: reduceMotion))
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Size.fab + Theme.Spacing.xxl)
            }
            .scrollIndicators(.hidden)
            // The bar rides on the scroll view so content fades softly beneath it, never cut mid-glyph.
            .safeAreaBar(edge: .top) {
                VStack(spacing: 0) {
                    bar(period)
                    if searching {
                        SearchField(prompt: "Search transactions", text: $query)
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .padding(.bottom, Theme.Spacing.xs)
                            .transition(.opacity)
                    }
                }
            }
            .scrollDismissesKeyboard(.immediately)
        }
        .paperBackground()
        .overlay(alignment: .bottomTrailing) {
            AddButton { sheet = .new(.expense) }
                .padding(Theme.Spacing.gutter)
        }
        .animation(Motion.quick, value: searching)
        .animation(Motion.quick, value: showsCalendar)
        .animation(Motion.step, value: offset)
        .animation(Motion.quick, value: entries.count)
        .onChange(of: offset) { selectedDay = nil }
        .entryEditor($sheet)
        .sheet(isPresented: $showsFilter) { FilterSheet(filter: $filter) }
    }

    private func bar(_ period: Period) -> some View {
        HStack(spacing: 0) {
            if allowsCalendar {
                iconButton(showsCalendar ? "Hide calendar" : "Show calendar", symbol: showsCalendar ? "list.bullet" : "calendar") {
                    showsCalendar.toggle()
                    if !showsCalendar { selectedDay = nil }
                }
            } else {
                Color.clear.frame(width: Theme.Size.barButton, height: Theme.Size.hit)
            }
            // Balances the two buttons on the right so the period stays centred.
            Color.clear.frame(width: Theme.Size.barButton, height: Theme.Size.hit)
            Spacer(minLength: 0)
            PeriodNavigator(title: period.title, isCurrent: offset == 0, step: { offset += $0 }, reset: { offset = 0 })
            Spacer(minLength: 0)
            iconButton("Filter", symbol: "line.3.horizontal.decrease") { showsFilter = true }
                .overlay(alignment: .topTrailing) {
                    if filter.isActive {
                        Circle().fill(Theme.accent).frame(width: 7, height: 7).padding(8)
                            .accessibilityHidden(true)
                    }
                }
                .accessibilityValue(filter.isActive ? "On" : "Off")
            iconButton(searching ? "Close search" : "Search", symbol: searching ? "xmark" : "magnifyingglass") {
                searching.toggle()
                if !searching { query = "" }
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }

    private func iconButton(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(title, systemImage: symbol, action: action)
            .labelStyle(.iconOnly)
            .font(.system(size: 18))
            .foregroundStyle(Theme.ink)
            .frame(width: Theme.Size.barButton, height: Theme.Size.hit)
            .contentShape(.rect)
            .buttonStyle(PressStyle())
    }

    /// "AUGUST" for this year, "AUGUST 2025" for any other.
    private func monthTitle(_ day: Date) -> String {
        Calendar.current.isDate(day, equalTo: .now, toGranularity: .year)
            ? day.formatted(.dateTime.month(.wide))
            : day.formatted(.dateTime.month(.wide).year())
    }

    private func emptyText(hasAny: Bool) -> String {
        if hasAny { return "Nothing matches. Change the filters or search, or tap to add a transaction." }
        if selectedDay != nil { return "Nothing on this day. Tap to add a transaction." }
        return "You don't have any transactions for this time period. Tap to add one."
    }
}
