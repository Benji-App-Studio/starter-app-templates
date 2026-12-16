import Charts
import SwiftUI

/// One metric over the range: a serif headline, then Calendar (a 24-hour grid of the days), Graph (a bar
/// per day against the average) or Entries (every entry behind the number, by day).
struct MetricDetailView: View {
    let metric: TrendMetric
    let entries: [LogEntry]
    let profileName: String
    @State private var range: TrendRange
    @State private var mode = Mode.calendar
    @State private var route: LogRoute?
    @State private var grown = false
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    enum Mode: String, CaseIterable { case calendar = "Calendar", graph = "Graph", entries = "Entries" }

    init(metric: TrendMetric, initialRange: TrendRange, entries: [LogEntry], profileName: String) {
        self.metric = metric
        self.entries = entries
        self.profileName = profileName
        _range = State(initialValue: initialRange)
    }

    private var days: [Date] { range.days() }
    private var counted: [Date] { TrendMetric.countedDays(days, entries: entries) }
    private var metricEntries: [LogEntry] {
        let kinds = metric.kinds
        return entries.filter { kinds.contains($0.kind) }
    }
    private var current: Double? { metric.rangeValue(days: days, entries: entries, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes) }
    private var previous: Double? { metric.rangeValue(days: range.days(offset: 1), entries: entries, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes) }
    private var parts: [TrendPart] { metric.breakdown(days: days, entries: entries, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes) }

    /// "Averaged over the 2 days since you started logging", when tracking began inside the range.
    private var basis: String? {
        guard range != .day, !counted.isEmpty, counted.count < days.count, !metric.isPerSession else { return nil }
        return counted.count == 1 ? "Logging started today, so this is today's total." : "Averaged over the \(counted.count) days since logging started."
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                VStack(spacing: Theme.Spacing.xs) {
                    Text(current.map { metric.headline($0, unit: model.volumeUnit, range: range) } ?? "No entries yet")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .contentTransition(.numericText())
                    if let basis {
                        Text(basis)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.lg)
                SegmentedPicker(options: Mode.allCases.map { ($0, $0.rawValue) }, selection: $mode)
                    .padding(.horizontal, Theme.Spacing.gutter)
                Group {
                    switch mode {
                    case .calendar: calendar
                    case .graph: graph
                    case .entries: entryList
                    }
                }
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                .id(mode)
            }
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.step, value: mode)
            .animation(Motion.step, value: range)
        }
        .background(Theme.background)
        .navigationTitle(metric.title)
        .navigationSubtitle(profileName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Picker("Range", selection: $range) {
                        ForEach(TrendRange.allCases) { Text($0.longTitle).tag($0) }
                    }
                } label: {
                    HStack(spacing: Theme.Spacing.xxs) {
                        Text(range.title)
                        Image(systemName: "chevron.down").font(.caption.weight(.semibold))
                    }
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.ink)
                }
                .accessibilityLabel("Range, \(range.longTitle)")
            }
        }
        .sheet(item: $route) { LogSheet(draft: $0.draft) }
        .sensoryFeedback(.selection, trigger: range)
        .onAppear { withAnimation(Motion.fill) { grown = true } }
    }

    private var summary: some View {
        VStack(spacing: Theme.Spacing.lg) {
            if !parts.isEmpty {
                SeriesLegend(metric: metric, parts: parts, layout: .row)
                    .padding(.horizontal, Theme.Spacing.gutter)
            }
            ComparisonFooter(metric: metric, range: range, current: current, previous: previous)
        }
        .padding(.top, Theme.Spacing.sm)
    }

    // MARK: Calendar

    private var calendar: some View {
        VStack(spacing: Theme.Spacing.lg) {
            WeekGrid(days: days, entries: metricEntries, showsDayHeader: true) { route = .edit($0) }
                .id(range)
            summary
        }
    }

    // MARK: Graph

    /// One bar per day, stacked by part where the metric has parts (feeds by kind, breastfeeding by side).
    private var bars: [(day: Date, part: String, color: Color, value: Double)] {
        days.flatMap { day -> [(day: Date, part: String, color: Color, value: Double)] in
            let dayParts = metric.breakdown(days: [day], entries: entries, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes)
            if !dayParts.isEmpty { return dayParts.map { (day, $0.title, $0.color, $0.value) } }
            let value = metric.value(day: day, entries: entries, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes) ?? 0
            return [(day, metric.title, metric.seriesColor, value)]
        }
    }

    private var graph: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Chart {
                ForEach(Array(bars.enumerated()), id: \.offset) { _, bar in
                    BarMark(x: .value("Day", bar.day, unit: .day), y: .value(metric.title, grown ? bar.value : 0))
                        .foregroundStyle(bar.color)
                }
                if let current, !metric.isPerSession || metric == .sleepLongest {
                    RuleMark(y: .value("Average", current))
                        .foregroundStyle(Theme.ink)
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [2, 3]))
                        .annotation(position: .overlay, alignment: .leading) {
                            Text("AVG")
                                .font(Theme.Typeface.micro.weight(.bold))
                                .foregroundStyle(Theme.surface)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Theme.ink, in: .rect(cornerRadius: 4))
                        }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 1, dash: [3, 3])).foregroundStyle(Theme.hairline)
                    AxisValueLabel {
                        if let number = value.as(Double.self) { Text(metric.format(number, unit: model.volumeUnit)) }
                    }
                    .foregroundStyle(Theme.secondary)
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: range == .twoWeeks ? 2 : 1)) { _ in
                    AxisValueLabel(format: .dateTime.day(), centered: true)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .chartLegend(.hidden)
            .frame(height: 300)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
            .background(Theme.surface)
            summary
        }
    }

    // MARK: Entries

    private var entryList: some View {
        let start = days.first ?? .now
        let list = metricEntries.filter { $0.start >= start }
        let groups = Dictionary(grouping: list) { Calendar.current.startOfDay(for: $0.start) }
        return VStack(alignment: .leading, spacing: 0) {
            if list.isEmpty {
                EmptyNote(icon: metric.icon, title: "No entries in this range", message: "Entries you log will be listed here.")
            }
            ForEach(groups.keys.sorted(by: >), id: \.self) { day in
                Text(day.formatted(date: .abbreviated, time: .omitted))
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.lg)
                    .padding(.bottom, Theme.Spacing.xs)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
                ForEach((groups[day] ?? []).sorted { $0.start > $1.start }) { entry in
                    TimelineRow(entry: entry) { route = .edit(entry) }
                }
            }
        }
    }
}
