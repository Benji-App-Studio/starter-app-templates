import Foundation

/// Your body stats as Profile shows them: in your units, with a date to start from.
extension AppModel {
    private static let kilogramsPerPound = 0.453_592
    private static let centimetersPerInch = 2.54
    /// A slip of the finger must not give a weight of 1,540 lb.
    private static let possibleKilograms = 20.0...400.0
    private static let possibleCentimeters = 90.0...250.0

    /// Your weight in kg or lb.
    var shownWeight: Double? {
        get { weightKg.map { usesMetric ? $0 : $0 / Self.kilogramsPerPound } }
        set {
            guard !Self.looksEqual(newValue, shownWeight, digits: 1) else { return }
            weightKg = Self.possible(newValue.map { usesMetric ? $0 : $0 * Self.kilogramsPerPound }, in: Self.possibleKilograms)
        }
    }

    /// Your height in cm or in.
    var shownHeight: Double? {
        get { heightCm.map { usesMetric ? $0 : $0 / Self.centimetersPerInch } }
        set {
            guard !Self.looksEqual(newValue, shownHeight, digits: 0) else { return }
            heightCm = Self.possible(newValue.map { usesMetric ? $0 : $0 * Self.centimetersPerInch }, in: Self.possibleCentimeters)
        }
    }

    /// Your birth date, or the date the picker starts from before you choose one.
    var shownBirthDate: Date {
        get { birthDate ?? Calendar.current.date(byAdding: .year, value: -30, to: .now) ?? .now }
        set { birthDate = newValue }
    }

    /// A field gives back the rounded number it shows. That is not a change.
    private static func looksEqual(_ new: Double?, _ old: Double?, digits: Int) -> Bool {
        guard let new, let old else { return new == nil && old == nil }
        let scale = pow(10, Double(digits))
        return (new * scale).rounded() == (old * scale).rounded()
    }

    /// Nothing for an empty field or zero, else the nearest possible value.
    private static func possible(_ value: Double?, in range: ClosedRange<Double>) -> Double? {
        guard let value, value > 0 else { return nil }
        return min(max(value, range.lowerBound), range.upperBound)
    }
}
