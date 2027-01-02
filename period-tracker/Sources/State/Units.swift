import Foundation

/// Every way a body measurement is written. Values are stored metric.
nonisolated enum Units {
    private static let pounds = 2.204_622_6

    static func weightValue(_ kilograms: Double, metric: Bool) -> Double { metric ? kilograms : kilograms * pounds }
    static func kilograms(_ shown: Double, metric: Bool) -> Double { metric ? shown : shown / pounds }
    static func weight(_ kilograms: Double, metric: Bool) -> String {
        "\(weightValue(kilograms, metric: metric).formatted(.number.precision(.fractionLength(1)))) \(metric ? "kg" : "lb")"
    }

    static func temperatureValue(_ celsius: Double, metric: Bool) -> Double { metric ? celsius : celsius * 9 / 5 + 32 }
    static func celsius(_ shown: Double, metric: Bool) -> Double { metric ? shown : (shown - 32) * 5 / 9 }
    static func temperature(_ celsius: Double, metric: Bool) -> String {
        "\(temperatureValue(celsius, metric: metric).formatted(.number.precision(.fractionLength(metric ? 2 : 1)))) \(metric ? "°C" : "°F")"
    }
}

nonisolated extension Int {
    /// "1 day", "5 days"
    var days: String { self == 1 ? "1 day" : "\(self) days" }
    var weeks: String { self == 1 ? "1 week" : "\(self) weeks" }
}
