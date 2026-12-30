import Charts
import SwiftData
import SwiftUI

/// Stats: average mood over a week, month or year, the activities that lift or lower it, how moods
/// are spread, and a year in pixels.
struct StatsView: View {
    @Query(sort: \CheckIn.date) private var checkIns: [CheckIn]
    @State private var period = StatsPeriod.week
    @State private var anchor = Date.now
    @State private var showsJoy = true
    @State private var drawn = false

    var body: some View {
        let interval = period.interval(containing: anchor)
        let inPeriod = checkIns.filter { period.contains($0.date, in: interval) }
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Picker("Period", selection: $period) {
                    ForEach(StatsPeriod.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                averageCard(points(inPeriod, interval: interval), interval: interval)
                    .reveal(0)
                if let insight = MoodInsight(inPeriod) { InsightCard(insight: insight).reveal(1) }
                JoyDownCard(checkIns: inPeriod, showsJoy: $showsJoy)
                    .reveal(2)
                DistributionCard(checkIns: inPeriod)
                YearPixelsCard(checkIns: checkIns)
            }
            .padding(Theme.Spacing.gutter)
        }
        .paperBackground()
        .navigationTitle("Stats")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .animation(Motion.quick, value: period)
        .sensoryFeedback(.selection, trigger: period)
        .onAppear { withAnimation(Motion.fill.delay(Motion.lead * 3)) { drawn = true } }
    }

    private func averageCard(_ points: [MoodPoint], interval: DateInterval) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Average Mood")
            Chart(points) { point in
                if period == .month {
                    LineMark(x: .value("Day", point.date, unit: .day), y: .value("Mood", drawn ? point.average : 0))
                        .interpolationMethod(.monotone)
                        .foregroundStyle(Theme.plum)
                    PointMark(x: .value("Day", point.date, unit: .day), y: .value("Mood", drawn ? point.average : 0))
                        .foregroundStyle(Mood(clamping: Int(point.average.rounded())).color)
                } else {
                    BarMark(x: .value("Date", point.date, unit: period == .year ? .month : .day),
                            y: .value("Mood", drawn ? point.average + 0.15 : 0))
                        .foregroundStyle(Mood(clamping: Int(point.average.rounded())).color)
                        .clipShape(.rect(cornerRadius: 6))
                }
            }
            .chartYScale(domain: 0...4.2)
            .chartYAxis {
                AxisMarks(position: .leading, values: [0, 1, 2, 3, 4]) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let level = value.as(Int.self) {
                            Image(Mood(clamping: level).image)
                                .resizable()
                                .frame(width: 20, height: 20)
                        }
                    }
                }
            }
            .chartXAxis {
                switch period {
                case .week: AxisMarks(values: .stride(by: .day)) { AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true) }
                case .month: AxisMarks(values: .stride(by: .day, count: 7)) { AxisValueLabel(format: .dateTime.day()) }
                case .year: AxisMarks(values: .stride(by: .month)) { AxisValueLabel(format: .dateTime.month(.narrow), centered: true) }
                }
            }
            .chartXScale(domain: interval.start...interval.end)
            .frame(height: 200)
            .overlay {
                if points.isEmpty {
                    Text("No check-ins in this period")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .accessibilityLabel("Average mood chart")
            .accessibilityValue(points.isEmpty ? "No data" : "Average \(Mood(clamping: Int((points.map(\.average).reduce(0, +) / Double(points.count)).rounded())).word)")
            HStack {
                CircleIconButton(symbol: "chevron.left", label: "Previous \(period.rawValue)") {
                    anchor = period.shift(anchor, by: -1)
                }
                Spacer()
                Text(period.label(interval))
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                Spacer()
                CircleIconButton(symbol: "chevron.right", label: "Next \(period.rawValue)") {
                    anchor = period.shift(anchor, by: 1)
                }
                .disabled(period.contains(.now, in: interval))
                .opacity(period.contains(.now, in: interval) ? Theme.Opacity.disabled : 1)
            }
        }
        .card()
        .animation(Motion.fill, value: anchor)
    }

    private func points(_ checkIns: [CheckIn], interval: DateInterval) -> [MoodPoint] {
        let grouped = Dictionary(grouping: checkIns) { checkIn in
            period == .year
                ? DayMath.calendar.dateInterval(of: .month, for: checkIn.date)?.start ?? checkIn.date
                : DayMath.start(checkIn.date)
        }
        return grouped.map { date, items in
            MoodPoint(date: date, average: Double(items.map(\.mood).reduce(0, +)) / Double(items.count))
        }
        .sorted { $0.date < $1.date }
    }
}
