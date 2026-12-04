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

    static func weightUnit(metric: Bool) -> String { metric ? "kg" : "lb" }

    static func height(_ centimeters: Double, metric: Bool) -> String {
        if metric { return "\(Int(centimeters.rounded())) cm" }
        let inches = Int((centimeters / BodyMath.centimetersPerInch).rounded())
        return "\(inches / 12)′ \(inches % 12)″"
    }
}
