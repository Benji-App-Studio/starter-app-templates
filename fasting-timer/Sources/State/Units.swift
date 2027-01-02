import Foundation

/// Every way a body measurement is written. Values are stored metric.
nonisolated enum Units {
    static func weight(_ kilograms: Double, metric: Bool, decimals: Int = 1) -> String {
        let value = metric ? kilograms : kilograms * BodyMath.poundsPerKilogram
        let unit = metric ? "kg" : "lb"
        return "\(value.formatted(.number.precision(.fractionLength(decimals)))) \(unit)"
    }

    static func weightValue(_ kilograms: Double, metric: Bool) -> Double {
        metric ? kilograms : kilograms * BodyMath.poundsPerKilogram
    }

    static func kilograms(fromDisplay value: Double, metric: Bool) -> Double {
        metric ? value : value / BodyMath.poundsPerKilogram
    }

    /// "1.25 L" or "42 oz".
    static func water(_ milliliters: Int, metric: Bool) -> String {
        guard metric else { return "\(Int((Double(milliliters) / 29.5735).rounded())) oz" }
        return "\((Double(milliliters) / 1000).formatted(.number.precision(.fractionLength(0...2)))) L"
    }

    static func height(_ centimeters: Double, metric: Bool) -> String {
        if metric { return "\(Int(centimeters.rounded())) cm" }
        let inches = Int((centimeters / BodyMath.centimetersPerInch).rounded())
        return "\(inches / 12)′ \(inches % 12)″"
    }
}
