import Foundation

/// How weight and length are shown and typed. Stored values are always kilograms and centimetres.
enum BodyUnit: String, CaseIterable, Identifiable, Sendable {
    case metric, us

    static let ouncesPerKg = 35.27396195
    static let cmPerInch = 2.54

    var id: String { rawValue }
    var title: String { self == .metric ? "kg, cm" : "lb, in" }
    var lengthTitle: String { self == .metric ? "cm" : "in" }
    /// The unit on the growth chart's axis, where ounces would only add noise.
    var weightTitle: String { self == .metric ? "kg" : "lb" }

    func length(fromCm cm: Double) -> Double { self == .metric ? cm : cm / Self.cmPerInch }
    func cm(fromLength value: Double) -> Double { self == .metric ? value : value * Self.cmPerInch }
    func weight(fromKg kg: Double) -> Double { self == .metric ? kg : kg * Self.ouncesPerKg / 16 }

    /// "6.3 kg", or "13 lb 14 oz" the way a pediatrician says it.
    func formatWeight(_ kg: Double) -> String {
        guard self == .us else { return "\(kg.formatted(.number.precision(.fractionLength(0...2)))) kg" }
        let ounces = Int((kg * Self.ouncesPerKg).rounded())
        return ounces % 16 == 0 ? "\(ounces / 16) lb" : "\(ounces / 16) lb \(ounces % 16) oz"
    }

    func formatLength(_ cm: Double) -> String {
        "\(length(fromCm: cm).formatted(.number.precision(.fractionLength(0...1)))) \(lengthTitle)"
    }
}
