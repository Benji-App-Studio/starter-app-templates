import Foundation

/// Body measurements are stored metric; these format them in the unit the person picked.
enum Units {
    static let poundsPerKilo = 2.20462

    static func weight(_ kg: Double, imperial: Bool) -> String {
        imperial
            ? "\(Int((kg * poundsPerKilo).rounded())) lb"
            : "\(kg.formatted(.number.precision(.fractionLength(0...1)))) kg"
    }

    static func height(_ cm: Double, imperial: Bool) -> String {
        guard imperial else { return "\(Int(cm.rounded())) cm" }
        let inches = Int((cm / 2.54).rounded())
        return "\(inches / 12)\u{2032}\(inches % 12)\u{2033}"
    }
}
