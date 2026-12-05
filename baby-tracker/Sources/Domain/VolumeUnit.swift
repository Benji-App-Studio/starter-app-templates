import Foundation

/// How bottle, pump and drink amounts are shown and typed. Stored values are always millilitres.
enum VolumeUnit: String, CaseIterable, Identifiable, Sendable {
    case ml, oz

    var id: String { rawValue }
    static let mlPerOz = 29.5735

    var title: String { self == .ml ? "mL" : "fl oz" }

    func display(_ millilitres: Double) -> Double {
        self == .ml ? millilitres : millilitres / Self.mlPerOz
    }

    func millilitres(from value: Double) -> Double {
        self == .ml ? value : value * Self.mlPerOz
    }

    func format(_ millilitres: Double) -> String {
        let value = display(millilitres)
        let number = self == .ml
            ? value.formatted(.number.precision(.fractionLength(0)))
            : value.formatted(.number.precision(.fractionLength(0...1)))
        return "\(number) \(title)"
    }
}
