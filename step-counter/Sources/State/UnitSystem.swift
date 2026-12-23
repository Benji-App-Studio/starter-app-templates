import Foundation

enum UnitSystem: String, CaseIterable, Identifiable {
    case metric, imperial

    var id: String { rawValue }

    var title: String {
        switch self {
        case .metric: "Metric"
        case .imperial: "Imperial"
        }
    }

    var distanceUnit: UnitLength { self == .metric ? .kilometers : .miles }
    var distanceSymbol: String { self == .metric ? "km" : "mi" }
    var weightSymbol: String { self == .metric ? "kg" : "lb" }
}
