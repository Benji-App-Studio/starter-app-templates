import Foundation

/// The four dashboard figures; each opens a detail page with forecasts.
nonisolated enum Metric: String, CaseIterable, Identifiable, Sendable {
    case smokeFree, money, units, time

    var id: String { rawValue }

    var title: String {
        switch self {
        case .smokeFree: "Smoke-free for"
        case .money: "Money saved"
        case .units: "Cigarettes not smoked"
        case .time: "Time given back"
        }
    }

    var shortTitle: String {
        switch self {
        case .smokeFree: "Smoke-free"
        case .money: "Money"
        case .units: "Cigarettes"
        case .time: "Time"
        }
    }

    var symbol: String {
        switch self {
        case .smokeFree: "timer"
        case .money: "banknote"
        case .units: "nosign"
        case .time: "hourglass"
        }
    }
}
