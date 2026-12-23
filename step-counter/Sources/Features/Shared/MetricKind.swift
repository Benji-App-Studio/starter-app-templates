import SwiftUI

/// The numbers Stridely shows for a day or a range.
enum MetricKind: String, CaseIterable, Identifiable {
    case steps, calories, distance, minutes, floors

    var id: String { rawValue }

    var title: String {
        switch self {
        case .steps: "Steps"
        case .calories: "Calories"
        case .distance: "Distance"
        case .minutes: "Active time"
        case .floors: "Floors"
        }
    }

    var symbol: String {
        switch self {
        case .steps: "shoeprints.fill"
        case .calories: "flame.fill"
        case .distance: "location.fill"
        case .minutes: "clock.fill"
        case .floors: "stairs"
        }
    }

    var color: Color {
        switch self {
        case .steps: Theme.Metric.steps
        case .calories: Theme.Metric.calories
        case .distance: Theme.Metric.distance
        case .minutes: Theme.Metric.minutes
        case .floors: Theme.Metric.floors
        }
    }

    /// The raw value for a day, in the unit the charts plot (distance in the profile's unit).
    func value(of day: DayActivity, profile: Profile) -> Double {
        switch self {
        case .steps: Double(day.steps)
        case .calories: Double(ActivityMath.calories(steps: day.steps, weightKg: profile.weightKg))
        case .distance: Measurement(value: day.distance, unit: UnitLength.meters).converted(to: profile.units.distanceUnit).value
        case .minutes: Double(day.activeMinutes)
        case .floors: Double(day.floors)
        }
    }

    func value(of totals: ActivityTotals, profile: Profile) -> Double {
        switch self {
        case .steps: Double(totals.steps)
        case .calories: Double(ActivityMath.calories(steps: totals.steps, weightKg: profile.weightKg))
        case .distance: Measurement(value: totals.distance, unit: UnitLength.meters).converted(to: profile.units.distanceUnit).value
        case .minutes: Double(totals.minutes)
        case .floors: Double(totals.floors)
        }
    }

    func format(_ value: Double) -> String {
        switch self {
        case .distance: value.formatted(.number.precision(.fractionLength(1)))
        case .minutes: Formats.minutes(Int(value))
        default: Int(value.rounded()).formatted()
        }
    }

    func unit(_ profile: Profile) -> String {
        switch self {
        case .steps: "steps"
        case .calories: "kcal"
        case .distance: profile.units.distanceSymbol
        case .minutes: ""
        case .floors: "floors"
        }
    }
}
