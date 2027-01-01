import Charts
import SwiftUI

/// At which hours of the day the water is drunk, over the last 30 days.
struct HoursCard: View {
    let book: DayBook
    let today: String
    let unit: VolumeUnit

    private struct Hour: Identifiable { let id: Int; let ml: Double }

    var body: some View {
        let days = DayKey.recent(30, endingOn: today).compactMap { book.days[$0] }
        if days.count >= 3 {
            let hours = average(days)
            Card(spacing: Theme.Spacing.sm) {
                CardTitle("Your hours")
                Text(sentence(hours)).font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
                Chart(hours) { hour in
                    BarMark(x: .value("Hour", Double(hour.id) + 0.5), y: .value("Amount", hour.ml), width: .ratio(0.72))
                        .foregroundStyle(Theme.accent)
                        .clipShape(.rect(cornerRadius: 3))
                }
                .chartXScale(domain: 0...24)
                .chartYAxis(.hidden)
                .chartXAxis {
                    AxisMarks(values: [0, 6, 12, 18, 24]) { value in
                        AxisValueLabel(anchor: value.index == 0 ? .topLeading : value.index == 4 ? .topTrailing : .top) {
                            Text(name((value.as(Int.self) ?? 0) % 24)).font(.caption2).foregroundStyle(Theme.secondary)
                        }
                    }
                }
                .frame(height: 96)
                .accessibilityHidden(true)
            }
        }
    }

    private func average(_ days: [DayIntake]) -> [Hour] {
        var sums = [Double](repeating: 0, count: 24)
        for drink in days.flatMap(\.drinks) {
            sums[Calendar.current.component(.hour, from: drink.loggedAt)] += Double(drink.hydrationMl)
        }
        return sums.enumerated().map { Hour(id: $0.offset, ml: $0.element / Double(days.count)) }
    }

    private func sentence(_ hours: [Hour]) -> String {
        let total = hours.reduce(0) { $0 + $1.ml }
        guard total > 0 else { return "" }
        let morning = hours[..<12].reduce(0) { $0 + $1.ml } / total
        let evening = hours[18...].reduce(0) { $0 + $1.ml } / total
        if evening > 0.4 { return "Much of it comes in the evening. An early glass makes the night quieter." }
        if morning > 0.5 { return "Most of it comes before noon. A good start." }
        return "\(Int(morning * 100))% of your water comes before noon."
    }

    private func name(_ hour: Int) -> String {
        let date = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: .now) ?? .now
        return date.formatted(.dateTime.hour())
    }
}
