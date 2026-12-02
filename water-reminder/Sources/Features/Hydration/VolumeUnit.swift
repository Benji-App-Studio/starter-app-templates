import Foundation

/// The unit goals and cups are shown in. Amounts are always stored in millilitres.
enum VolumeUnit: String, CaseIterable, Identifiable {
    case ml
    case oz

    var id: String { rawValue }

    var symbol: String { rawValue }

    var title: String {
        switch self {
        case .ml: "Millilitres"
        case .oz: "US fluid ounces"
        }
    }

    /// The step of the amount sheet's minus and plus buttons, in this unit.
    var step: Int {
        switch self {
        case .ml: 50
        case .oz: 2
        }
    }
}
