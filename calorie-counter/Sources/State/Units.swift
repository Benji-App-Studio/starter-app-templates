import Foundation

/// Body measurements are stored metric; these format them in the unit the person picked.
nonisolated enum Units {
    static let poundsPerKilo = 2.20462

    static func weight(_ kg: Double, imperial: Bool) -> String {
        "\(number(imperial ? kg * poundsPerKilo : kg)) \(imperial ? "lb" : "kg")"
    }

    /// At most one decimal, in the person's own number format.
    static func number(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)).grouping(.never))
    }

    /// Reads a typed number with a comma or a point.
    static func parse(_ text: String) -> Double? {
        Double(text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
    }
}

extension Int {
    /// "1 day", "3 days".
    func counted(_ one: String, _ many: String? = nil) -> String {
        "\(formatted()) \(self == 1 ? one : many ?? one + "s")"
    }
}
