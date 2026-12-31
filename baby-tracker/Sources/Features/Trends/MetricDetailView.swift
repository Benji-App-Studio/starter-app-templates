import SwiftData
import SwiftUI

/// One metric over the range: the number, a bar per day against the average, the week as a 24-hour grid,
/// and every entry behind it.
struct MetricDetailView: View {
    enum Mode: Int, CaseIterable, Comparable {
        case graph, calendar, entries

        var title: String {
            switch self {
            case .graph: "Days"
            case .calendar: "24 hours"
            case .entries: "Entries"
            }
        }

        static func < (left: Mode, right: Mode) -> Bool { left.rawValue < right.rawValue }
    }

    let metric: TrendMetric
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Query private var entries: [LogEntry]
    @State private var mode = Mode.graph

    init(metric: TrendMetric, profile: Profile) {
        self.metric = metric
        let id = profile.id
        _entries = Query(filter: #Predicate { $0.profileID == id }, sort: \.start)
    }

    var body: some View {
        let book = TrendBook(entries: entries, today: model.today, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes)
        let counted = book.counted(navigator.range)
        let current = metric.value(over: counted, book: book)
        let parts = metric.breakdown(over: counted, book: book)
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                VStack(spacing: Theme.Spacing.xs) {
                    Text(current.map { metric.headline($0, unit: model.units.volume, range: navigator.range) } ?? "Nothing logged yet")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                        .accessibilityAddTraits(.isHeader)
                    Text(basis(counted, today: book.today))
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                    ComparisonNote(metric: metric, range: navigator.range, current: current,
                                   previous: metric.value(over: book.counted(navigator.range, offset: 1), book: book))
                }
                .multilineTextAlignment(.center)
                .animation(Motion.step, value: navigator.range)
                SegmentedPicker(options: Mode.allCases.map { ($0, $0.title) }, selection: $mode)
                TimePages(value: mode) { mode in
                    switch mode {
                    case .graph: MetricChart(metric: metric, range: navigator.range, average: current, book: book)
                    case .calendar:
                        WeekGrid(days: navigator.range.days(endingAt: model.today), entries: own, showsDayHeader: true) { navigator.edit($0) }
                    case .entries: entryList
                    }
                }
                if mode != .entries, !parts.isEmpty { SeriesLegend(metric: metric, parts: parts) }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .navigationTitle(metric.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .primaryAction) { RangeMenu() } }
    }

    private var own: [LogEntry] {
        let kinds = metric.kinds
        return entries.filter { kinds.contains($0.kind) }
    }

    /// Says what the number was counted over, so an average never surprises.
    private func basis(_ counted: [DateInterval], today: Date) -> String {
        guard counted.first?.start != today else { return "Today so far" }
        let days = counted.count == 1 ? "1 full day" : "\(counted.count) full days"
        return metric == .sleepLongest ? "In the last \(days)" : "Average of \(days), without today"
    }

    @ViewBuilder
    private var entryList: some View {
        let start = navigator.range.days(endingAt: model.today).first ?? model.today
        let days = Dictionary(grouping: own.filter { $0.start >= start }) { Calendar.current.startOfDay(for: $0.start) }
        if days.isEmpty {
            EmptyNote(icon: metric.icon, title: "No entries in this range", message: "What you log is listed here.")
        } else {
            VStack(spacing: Theme.Spacing.xl) {
                ForEach(days.keys.sorted(by: >), id: \.self) { day in
                    ListSection(title: Format.day(day)) {
                        ForEach((days[day] ?? []).sorted { $0.start > $1.start }) { entry in
                            TimelineRow(entry: entry) { navigator.edit(entry) }
                        }
                    }
                }
            }
        }
    }
}
