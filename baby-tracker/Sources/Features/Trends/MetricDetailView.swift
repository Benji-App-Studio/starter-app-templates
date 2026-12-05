import Charts
import SwiftUI

/// One metric over the range: headline, a comparison sentence, and Calendar / Graph / Entries views.
struct MetricDetailView: View {
    let metric: TrendMetric
    let entries: [LogEntry]
    @State private var range: TrendRange
    @State private var mode = Mode.graph
    @State private var route: LogRoute?
    @State private var grown = false
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    enum Mode: String, CaseIterable { case calendar = "Calendar", graph = "Graph", entries = "Entries" }

    init(metric: TrendMetric, initialRange: TrendRange, entries: [LogEntry]) {
        self.metric = metric
        self.entries = entries
        _range = State(initialValue: initialRange == .day ? .week : initialRange)
    }

    private var days: [Date] { range.days() }
    private var values: [(day: Date, value: Double)] {
        days.map { ($0, metric.value(day: $0, entries: entries, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes) ?? 0) }
    }
    private var current: Double? { metric.rangeValue(days: days, entries: entries, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes) }
    private var previous: Double? { metric.rangeValue(days: range.days(offset: 1), entries: entries, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes) }

    private var comparison: String {
        guard let current, let previous, previous > 0 else { return "Not enough data from the previous \(range.rawValue) days to compare." }
        let noun: String = switch metric.unit {
        case .count: metric == .naps ? "naps" : (metric == .diapers ? "changes" : "sessions")
        case .duration: metric.isPerSession ? "time per session" : "time"
        case .volume: "milk"
        }
        if abs(current - previous) / previous < 0.03 { return "About the same as the previous \(range.rawValue) days." }
        return "\(current > previous ? "More" : "Less") \(noun) than the previous \(range.rawValue) days."
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                SegmentedPicker(options: [(TrendRange.week, "7d"), (TrendRange.twoWeeks, "14d")], selection: $range)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(current.map { metric.headline($0, unit: model.volumeUnit) } ?? "No data yet")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                    Text(comparison)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                SegmentedPicker(options: Mode.allCases.map { ($0, $0.rawValue) }, selection: $mode)
                Group {
                    switch mode {
                    case .graph: graph
                    case .calendar: calendar
                    case .entries: entryList
                    }
                }
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                .id(mode)
            }
            .padding(Theme.Spacing.gutter)
            .animation(Motion.step, value: mode)
            .animation(Motion.step, value: range)
        }
        .background(Theme.background)
        .navigationTitle(metric.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $route) { LogSheet(draft: $0.draft) }
        .onAppear { withAnimation(Motion.fill) { grown = true } }
    }

    private var graph: some View {
        Chart {
            ForEach(values, id: \.day) { item in
                BarMark(x: .value("Day", item.day, unit: .day), y: .value(metric.title, grown ? item.value : 0))
                    .foregroundStyle(metric.section == .sleep ? LogKind.sleep.barColor : (metric.section == .diaper ? LogKind.diaper.barColor : LogKind.breastfeed.barColor))
                    .clipShape(.rect(cornerRadius: 4))
            }
            if let current {
                RuleMark(y: .value("Average", current))
                    .foregroundStyle(Theme.ink.opacity(0.6))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .annotation(position: .top, alignment: .leading) {
                        Text("AVG").font(Theme.Typeface.micro.weight(.bold)).foregroundStyle(Theme.secondary)
                    }
            }
        }
        .chartYAxis {
            AxisMarks { value in
                AxisGridLine()
                AxisValueLabel {
                    if let number = value.as(Double.self) { Text(metric.format(number, unit: model.volumeUnit)) }
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: range == .twoWeeks ? 2 : 1)) { _ in
                AxisValueLabel(format: .dateTime.weekday(.narrow))
            }
        }
        .frame(height: 240)
        .padding(Theme.Spacing.md)
        .cardSurface()
    }

    private var calendar: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 7), spacing: Theme.Spacing.xs) {
            ForEach(values, id: \.day) { item in
                VStack(spacing: 2) {
                    Text(item.day.formatted(.dateTime.day()))
                        .font(Theme.Typeface.micro.weight(.semibold))
                        .foregroundStyle(Theme.secondary)
                    Text(item.value > 0 ? metric.format(item.value, unit: model.volumeUnit) : "–")
                        .font(Theme.Typeface.micro.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(Theme.surface, in: .rect(cornerRadius: 10))
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var entryList: some View {
        let kinds = Set(metric.activities.map(\.kind))
        let list = entries.filter { kinds.contains($0.kind) && $0.start >= (days.first ?? .now) }.sorted { $0.start > $1.start }
        return VStack(spacing: 0) {
            if list.isEmpty {
                EmptyNote(icon: metric.icon, title: "No entries in this range", message: "Entries you log will be listed here.")
            }
            ForEach(list) { entry in
                HStack {
                    Text(Format.day(entry.start))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .frame(width: 84, alignment: .leading)
                    CardEntryRow(entry: entry) { route = .edit(entry) }
                }
                .padding(.horizontal, Theme.Spacing.md)
            }
        }
        .cardSurface()
    }
}
