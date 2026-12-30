import Charts
import SwiftUI

/// Confidence as weather over the period: each day of a week or a month, or the average of each month
/// of a year.
struct ConfidenceHistory: View {
    let checkIns: [CheckIn]
    let range: HistoryRange

    private struct Point: Identifiable {
        let date: Date
        let level: Double
        var id: Date { date }
        var weather: Confidence? { Confidence(rawValue: Int(level.rounded())) }
    }

    var body: some View {
        Chart(points) { point in
            LineMark(x: .value("Day", point.date), y: .value("Confidence", point.level))
                .interpolationMethod(.monotone)
                .lineStyle(StrokeStyle(lineWidth: Theme.Stroke.progress, lineCap: .round))
                .foregroundStyle(Theme.accent)
            PointMark(x: .value("Day", point.date), y: .value("Confidence", point.level))
                .symbol {
                    if range == .month {
                        Circle()
                            .fill(Theme.accent)
                            .frame(width: Theme.Size.historyDot, height: Theme.Size.historyDot)
                    } else {
                        point.weather?.art.image
                            .resizable()
                            .scaledToFit()
                            .frame(width: Theme.Size.historyWeather, height: Theme.Size.historyWeather)
                    }
                }
                .accessibilityLabel(Text(point.date, format: range == .year ? .dateTime.month(.wide) : .dateTime.day().month(.wide)))
                .accessibilityValue(point.weather?.title ?? "")
        }
        .chartXScale(domain: range.dates().lowerBound...Calendar.current.startOfDay(for: .now), range: .plotDimension(padding: Theme.Spacing.xl))
        .chartYScale(domain: 0.5...5.5)
        .chartXAxis {
            switch range {
            case .week:
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow), centered: false)
                }
            case .month:
                AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                    AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                }
            case .year:
                AxisMarks(values: .stride(by: .month, count: 2)) { _ in
                    AxisValueLabel(format: .dateTime.month(.abbreviated))
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: Confidence.allCases.map { Double($0.rawValue) }) { value in
                AxisGridLine().foregroundStyle(Theme.rail)
                if let level = value.as(Double.self), let confidence = Confidence(rawValue: Int(level)), confidence != .slightly, confidence != .fairly {
                    AxisValueLabel {
                        confidence.art.image
                            .resizable()
                            .scaledToFit()
                            .frame(width: Theme.Size.tagArt, height: Theme.Size.tagArt)
                            .accessibilityHidden(true)
                    }
                }
            }
        }
        .frame(height: Theme.Size.chart)
        .card()
    }

    private var points: [Point] {
        let calendar = Calendar.current
        let answered = checkIns.filter { $0.confidence != nil }
        let groups = Dictionary(grouping: answered) { calendar.dateInterval(of: range.step, for: $0.date)?.start ?? $0.date }
        return groups
            .map { start, rows in
                Point(date: max(start, range.dates().lowerBound), level: Double(rows.compactMap(\.confidence).reduce(0, +)) / Double(rows.count))
            }
            .sorted { $0.date < $1.date }
    }
}
