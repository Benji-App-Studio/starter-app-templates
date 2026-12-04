import Foundation

/// How the weight question shows weights. Stored answers are always kilograms.
enum WeightUnit: String, CaseIterable, Identifiable, Sendable {
    case kg, lbs
    var id: String { rawValue }
}
