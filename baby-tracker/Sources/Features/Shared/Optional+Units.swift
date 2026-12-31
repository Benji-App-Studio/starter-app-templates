import Foundation

/// Stored measurements seen in the unit the person types in, for bindings to number fields.
extension Optional where Wrapped == Double {
    subscript(volume unit: VolumeUnit) -> Double? {
        get { map(unit.display) }
        set { self = newValue.map(unit.millilitres) }
    }

    subscript(length unit: BodyUnit) -> Double? {
        get { map(unit.length) }
        set { self = newValue.map(unit.cm) }
    }

    subscript(temperature unit: TemperatureUnit) -> Double? {
        get { map(unit.value) }
        set { self = newValue.map(unit.celsius) }
    }

    /// The whole pounds of a weight kept in kilograms. Writing them keeps the ounces.
    var pounds: Double? {
        get { wholeOunces.map { ($0 / 16).rounded(.down) } }
        set { setWeight(pounds: newValue, ounces: ounces) }
    }

    /// The ounces over the whole pounds; empty at zero.
    var ounces: Double? {
        get {
            guard let left = wholeOunces?.truncatingRemainder(dividingBy: 16), left > 0 else { return nil }
            return left
        }
        set { setWeight(pounds: pounds, ounces: newValue) }
    }

    /// In tenths, so a weight typed as "8 oz" does not come back as 7.99.
    private var wholeOunces: Double? { map { ($0 * BodyUnit.ouncesPerKg * 10).rounded() / 10 } }

    private mutating func setWeight(pounds: Double?, ounces: Double?) {
        let total = (pounds ?? 0) * 16 + (ounces ?? 0)
        self = total > 0 ? total / BodyUnit.ouncesPerKg : nil
    }
}
