import Foundation

/// The unit weights are typed and shown in. Stored weights are always kilograms.
enum WeightUnit: String, CaseIterable, Identifiable, Sendable {
    case kg, lb

    var id: String { rawValue }

    static let poundsPerKilogram = 2.2046226218

    /// One tap of − / + or one step of a scrub: 2.5 kg or 5 lb.
    var step: Double {
        switch self {
        case .kg: 2.5
        case .lb: 5
        }
    }

    func fromKilograms(_ kg: Double) -> Double {
        self == .kg ? kg : kg * Self.poundsPerKilogram
    }

    /// Kilograms shown in this unit, to one decimal: what a set-table field displays.
    func display(_ kg: Double) -> Double {
        (fromKilograms(kg) * 10).rounded() / 10
    }

    func toKilograms(_ value: Double) -> Double {
        self == .kg ? value : value / Self.poundsPerKilogram
    }
}
