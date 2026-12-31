import Foundation

enum GrowthMetric: String, CaseIterable, Identifiable, Hashable {
    case weight, height, head

    var id: String { rawValue }

    var title: String {
        switch self {
        case .weight: "Weight"
        case .height: "Height"
        case .head: "Head size"
        }
    }

    /// The hand-drawn icon for this measurement.
    var icon: String {
        switch self {
        case .weight: "icon-weight"
        case .height: "icon-height"
        case .head: "icon-head"
        }
    }

    func unit(_ body: BodyUnit) -> String { self == .weight ? body.weightTitle : body.lengthTitle }

    /// The stored value in the unit of the chart's axis.
    func plotted(_ value: Double, in body: BodyUnit) -> Double {
        self == .weight ? body.weight(fromKg: value) : body.length(fromCm: value)
    }

    func value(_ entry: LogEntry) -> Double? {
        switch self {
        case .weight: entry.weightKg
        case .height: entry.heightCm
        case .head: entry.headCm
        }
    }

    func format(_ value: Double, in body: BodyUnit) -> String {
        self == .weight ? body.formatWeight(value) : body.formatLength(value)
    }

    /// Age in months, with a fraction, for the chart's x axis.
    static func months(from birth: Date, to date: Date) -> Double {
        let calendar = Calendar.current
        let parts = calendar.dateComponents([.month, .day], from: birth, to: date)
        return Double(max(0, parts.month ?? 0)) + Double(max(0, parts.day ?? 0)) / 30.44
    }
}
