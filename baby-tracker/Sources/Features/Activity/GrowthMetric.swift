import Foundation

enum GrowthMetric: String, CaseIterable, Identifiable, Hashable {
    case weight, height, head

    var id: String { rawValue }

    var title: String {
        switch self {
        case .weight: "Weight"
        case .height: "Height"
        case .head: "Head Size"
        }
    }

    var unit: String { self == .weight ? "kg" : "cm" }

    func value(_ entry: LogEntry) -> Double? {
        switch self {
        case .weight: entry.weightKg
        case .height: entry.heightCm
        case .head: entry.headCm
        }
    }

    func format(_ value: Double) -> String {
        self == .weight ? Format.weight(value) : Format.length(value)
    }
}
