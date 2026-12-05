import Foundation

/// Number formatting shared by every screen.
enum Formats {
    static func distance(_ meters: Double, units: UnitSystem, digits: Int = 1) -> String {
        let value = Measurement(value: meters, unit: UnitLength.meters).converted(to: units.distanceUnit).value
        return value.formatted(.number.precision(.fractionLength(digits)))
    }

    static func distanceWithUnit(_ meters: Double, units: UnitSystem) -> String {
        "\(distance(meters, units: units)) \(units.distanceSymbol)"
    }

    static func weight(_ kilograms: Double, units: UnitSystem) -> String {
        let value = units == .metric ? kilograms : kilograms * 2.204_62
        return value.formatted(.number.precision(.fractionLength(1)))
    }

    /// 32:05 or 1:02:05.
    static func clock(_ seconds: Double) -> String {
        let total = max(0, Int(seconds))
        let hours = total / 3600
        let minutes = total / 60 % 60
        let secs = total % 60
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, secs)
            : String(format: "%d:%02d", minutes, secs)
    }

    /// Pace per kilometer or mile, as 9'45".
    static func pace(secondsPerKm: Double?, units: UnitSystem) -> String {
        guard let secondsPerKm, secondsPerKm.isFinite, secondsPerKm > 0 else { return "–" }
        let perUnit = units == .metric ? secondsPerKm : secondsPerKm * 1.609_34
        let total = Int(perUnit.rounded())
        return "\(total / 60)'\(String(format: "%02d", total % 60))\""
    }

    /// 1h 12m or 34m.
    static func minutes(_ minutes: Int) -> String {
        minutes >= 60 ? "\(minutes / 60)h \(minutes % 60)m" : "\(minutes)m"
    }

    static func compact(_ value: Int) -> String {
        value.formatted(.number.notation(.compactName).precision(.fractionLength(0...1)))
    }
}
