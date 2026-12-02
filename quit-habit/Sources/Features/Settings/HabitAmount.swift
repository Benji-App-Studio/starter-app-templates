import SwiftUI

/// One of the two numbers behind the counter, typed in a sheet: units a day or the daily cost. Holds
/// the range, the step, how text is read and the line shown under the field.
enum HabitAmount {
    case units, cost

    var title: String {
        switch self {
        case .units: "On a typical day"
        case .cost: "Daily spend"
        }
    }

    var keyboard: UIKeyboardType {
        switch self {
        case .units: .numberPad
        case .cost: .decimalPad
        }
    }

    var range: ClosedRange<Double> {
        switch self {
        case .units: Double(QuitProfile.unitsRange.lowerBound)...Double(QuitProfile.unitsRange.upperBound)
        case .cost: QuitProfile.costRange
        }
    }

    /// Longest text the field keeps: whole digits, and for money a separator and two decimals.
    var maxWholeDigits: Int { self == .units ? 4 : 3 }
    var maxFractionDigits: Int { self == .units ? 0 : 2 }

    func value(in profile: QuitProfile) -> Double {
        switch self {
        case .units: Double(profile.unitsPerDay)
        case .cost: profile.costPerDay
        }
    }

    /// The value one press of − or + away, using the same steps the counter has always used.
    func stepped(_ value: Double, by direction: Int, in profile: QuitProfile) -> Double {
        var next = profile
        switch self {
        case .units:
            next.unitsPerDay = Int(value.rounded())
            next.stepUnits(by: direction)
            return Double(next.unitsPerDay)
        case .cost:
            next.costPerDay = value
            next.stepCost(by: Double(direction))
            return next.costPerDay
        }
    }

    func apply(_ value: Double, to profile: inout QuitProfile) {
        switch self {
        case .units: profile.unitsPerDay = Int(value.rounded())
        case .cost: profile.costPerDay = (value * 100).rounded() / 100
        }
    }

    /// The number as the field shows it, in the person's own decimal style.
    func text(_ value: Double) -> String {
        switch self {
        case .units: Int(value.rounded()).formatted(.number.grouping(.never))
        case .cost: value.formatted(.number.grouping(.never).precision(.fractionLength(0...2)))
        }
    }

    /// Reads typed text, accepting the person's decimal separator ("7,5" in much of Europe).
    func parse(_ text: String) -> Double? {
        guard !text.isEmpty else { return nil }
        return try? Double(text, format: .number.grouping(.never))
    }

    func label(_ value: Double, habit: Habit, currency: QuitCurrency) -> String {
        switch self {
        case .units: habit.units(value)
        case .cost: currency.format(value)
        }
    }

    func help(habit: Habit, currency: QuitCurrency) -> String {
        switch self {
        case .units:
            "\(habit.unitMany.prefix(1).uppercased() + habit.unitMany.dropFirst()) you used to have on a typical day, from \(Int(range.lowerBound).formatted()) to \(Int(range.upperBound).formatted())."
        case .cost:
            "What it used to cost each day, up to \(currency.format(range.upperBound, fractionDigits: 0)). Type 0 if it cost you nothing."
        }
    }

    func tooLow(habit: Habit) -> String {
        switch self {
        case .units: "Type at least 1 \(habit.unitOne) a day."
        case .cost: "The cost cannot be below 0."
        }
    }

    func tooHigh(habit: Habit, currency: QuitCurrency) -> String {
        switch self {
        case .units: "That is more than the counter takes. Type \(Int(range.upperBound).formatted()) or less."
        case .cost: "That is more than the counter takes. Type \(currency.format(range.upperBound, fractionDigits: 0)) or less."
        }
    }
}
