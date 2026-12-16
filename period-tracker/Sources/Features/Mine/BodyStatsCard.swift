import SwiftUI

/// Water today and this week, the latest weight and temperature, and workouts this month.
struct BodyStatsCard: View {
    let logs: [DayLog]

    private var today: DayLog? { logs.first { DayKey.isSameDay($0.day, .now) } }

    private var weekWater: Double {
        let since = DayKey.add(-6, to: .now)
        let glasses = logs.filter { $0.day >= since }.map(\.waterGlasses).reduce(0, +)
        return Double(glasses) / 7
    }

    private var latestWeight: Double? { logs.last { $0.weightKg != nil }?.weightKg }
    private var latestTemperature: Double? { logs.last { $0.temperatureC != nil }?.temperatureC }

    private var monthWorkouts: Int {
        let start = DayKey.monthStart(.now)
        return logs.filter { $0.day >= start }.map(\.workouts.count).reduce(0, +)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Body")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            AdaptiveRow {
                StatTile(value: "\(today?.waterGlasses ?? 0)", unit: "/ \(CycleConfig.waterGoalGlasses)", title: "Glasses today")
                StatTile(value: weekWater.formatted(.number.precision(.fractionLength(1))), unit: "a day", title: "Water this week")
            }
            .fixedSize(horizontal: false, vertical: true)
            AdaptiveRow {
                StatTile(value: latestWeight.map { $0.formatted(.number.precision(.fractionLength(0...1))) } ?? "–", unit: "kg", title: "Latest weight")
                StatTile(value: latestTemperature.map { $0.formatted(.number.precision(.fractionLength(1))) } ?? "–", unit: "°C", title: "Latest temp.")
                StatTile(value: "\(monthWorkouts)", unit: "", title: "Workouts this month")
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }
}
