import SwiftData
import SwiftUI

/// History: a day, week, month or year at a time, for any metric, with comparisons and records.
struct InsightsView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(Profile.self) private var profile
    @Query(sort: \DayActivity.day) private var days: [DayActivity]
    @State private var range = InsightsRange.week
    @State private var offset = 0
    @State private var metric = MetricKind.steps

    private var calendar: Calendar { DateMath.calendar(weekStartsMonday: profile.weekStartsMonday) }
    private var index: ActivityIndex { ActivityIndex(days: days) }

    var body: some View {
        let index = index
        let interval = range.interval(offset: offset, calendar: calendar)
        let previous = range.interval(offset: offset - 1, calendar: calendar)
        let bars = bars(in: interval, index: index)
        let filled = bars.filter { $0.value > 0 }
        let total = metric.value(of: index.totals(from: interval.start, to: interval.end), profile: profile)
        let headline = range == .day ? total : dailyAverage(interval: interval, index: index)
        let average = range == .day
            ? (filled.isEmpty ? 0 : filled.map(\.value).reduce(0, +) / Double(filled.count))
            : headline
        let comparison = comparison(interval: interval, previous: previous, index: index, headline: headline)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Picker("Range", selection: $range) {
                        ForEach(InsightsRange.allCases) { Text($0.letter).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    metricPicker

                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        pager(interval)
                        ViewThatFits(in: .horizontal) {
                            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.lg) { figures(total: total, average: headline) }
                            VStack(alignment: .leading, spacing: Theme.Spacing.sm) { figures(total: total, average: headline) }
                        }
                        if index.isEmpty {
                            empty
                        } else {
                            InsightsChart(bars: bars, range: range, domain: interval, metric: metric, average: average,
                                          goal: goalLine)
                                .id(range)
                                .transition(.opacity)
                        }
                    }
                    .card()

                    if !index.isEmpty {
                        ComparisonCard(metric: metric, comparison: comparison, unit: metric.unit(profile))
                        if range != .day {
                            AverageDayCard(hourly: index.averageDay(from: interval.start, to: interval.end))
                        }
                        ActiveTimesCard(parts: index.activeTimes(from: interval.start, to: interval.end))
                        AllTimeCard(index: index)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.gated(Motion.chart, reduceMotion: reduceMotion), value: range)
                .animation(Motion.gated(Motion.chart, reduceMotion: reduceMotion), value: offset)
                .animation(Motion.gated(Motion.chart, reduceMotion: reduceMotion), value: metric)
            }
            .background(Theme.background)
            .navigationTitle("Insights")
            .onChange(of: range) { offset = 0 }
            .sensoryFeedback(.selection, trigger: range)
            .sensoryFeedback(.selection, trigger: metric)
            .sensoryFeedback(.selection, trigger: offset)
        }
    }

    private var metricPicker: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(MetricKind.allCases) { kind in
                    let isOn = kind == metric
                    Button { metric = kind } label: {
                        Label(kind.title, systemImage: kind.symbol)
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: Theme.Size.tap)
                            .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                            .background(isOn ? kind.color : Theme.surface, in: .capsule)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    private func pager(_ interval: DateInterval) -> some View {
        HStack {
            Button { offset -= 1 } label: {
                Image(systemName: "chevron.left").frame(width: Theme.Size.tap, height: Theme.Size.tap)
            }
            .accessibilityLabel("Earlier")
            Spacer()
            Text(range.title(for: interval, offset: offset))
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
            Spacer()
            Button { offset += 1 } label: {
                Image(systemName: "chevron.right").frame(width: Theme.Size.tap, height: Theme.Size.tap)
            }
            .disabled(offset >= 0)
            .accessibilityLabel("Later")
        }
        .font(.body.weight(.semibold))
        .foregroundStyle(Theme.accent)
        .buttonStyle(PressStyle())
    }

    @ViewBuilder
    private func figures(total: Double, average: Double) -> some View {
        figure(range == .day ? "Total" : "Daily average", average)
        if range != .day { figure("Total", total) }
    }

    private func figure(_ title: String, _ value: Double) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                Text(metric.format(value))
                    .font(Theme.Typeface.title)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Text(metric.unit(profile))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .foregroundStyle(Theme.ink)
        }
        .accessibilityElement(children: .combine)
    }

    private var goalLine: Double? {
        guard metric == .steps, range != .day else { return nil }
        return Double(profile.stepGoal)
    }

    private var empty: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Mascot(pose: .rest, size: Theme.Size.mascotSmall)
            Text("Nothing counted yet")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text("Your history fills in as you walk.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: Theme.Size.chart)
    }

    /// The metric over the period divided by the days that had steps.
    private func dailyAverage(interval: DateInterval, index: ActivityIndex) -> Double {
        let totals = index.totals(from: interval.start, to: interval.end)
        return totals.activeDays > 0 ? metric.value(of: totals, profile: profile) / Double(totals.activeDays) : 0
    }

    /// Like against like: a day against the day before up to the same hour while it is still today,
    /// longer periods by their daily average, so a week that has only just started is fair to the last one.
    private func comparison(interval: DateInterval, previous: DateInterval, index: ActivityIndex,
                            headline: Double) -> PeriodComparison {
        guard range == .day else {
            return PeriodComparison(title: "Daily average against the \(range.noun) before",
                                    nowLabel: offset == 0 ? "This \(range.noun)" : "This \(range.noun) shown",
                                    beforeLabel: offset == 0 ? "Last \(range.noun)" : "The \(range.noun) before", now: headline,
                                    before: dailyAverage(interval: previous, index: index))
        }
        let before = index.activity(on: previous.start)
        let fullBefore = before.map { metric.value(of: $0, profile: profile) } ?? 0
        guard offset == 0, let before, before.steps > 0 else {
            return PeriodComparison(title: "Against the day before", nowLabel: "This day", beforeLabel: "The day before",
                                    now: headline, before: fullBefore)
        }
        let hour = calendar.component(.hour, from: .now)
        let soFar = before.hourly.prefix(hour + 1).reduce(0, +)
        return PeriodComparison(title: "Against yesterday at this time", nowLabel: "Today so far",
                                beforeLabel: "Yesterday by now", now: headline,
                                before: fullBefore * Double(soFar) / Double(before.steps))
    }

    private func bars(in interval: DateInterval, index: ActivityIndex) -> [InsightsBar] {
        switch range {
        case .day:
            guard let day = index.activity(on: interval.start) else { return [] }
            let dayValue = metric.value(of: day, profile: profile)
            return day.hourly.enumerated().compactMap { hour, steps in
                guard let start = calendar.date(byAdding: .hour, value: hour, to: interval.start) else { return nil }
                let share = day.steps > 0 ? Double(steps) / Double(day.steps) : 0
                let value = metric == .minutes ? Double(min(60, steps / 100)) : dayValue * share
                return InsightsBar(start: start, value: value)
            }
        case .week, .month:
            return DateMath.days(from: interval.start, to: interval.end).compactMap { day in
                index.activity(on: day).map { InsightsBar(start: day, value: metric.value(of: $0, profile: profile)) }
            }
        case .year:
            return (0..<12).compactMap { month in
                guard let start = calendar.date(byAdding: .month, value: month, to: interval.start),
                      let end = calendar.date(byAdding: .month, value: 1, to: start) else { return nil }
                let totals = index.totals(from: start, to: end)
                guard totals.activeDays > 0 else { return nil }
                return InsightsBar(start: start, value: metric.value(of: totals, profile: profile) / Double(totals.activeDays))
            }
        }
    }
}
