import Foundation

/// The main reason to change, asked in onboarding and shown again as "My compass".
nonisolated enum QuitReason: String, Codable, CaseIterable, Identifiable, Sendable {
    case health, family, wellBeing, money, child, freedom

    var id: String { rawValue }

    var title: String {
        switch self {
        case .health: "My health"
        case .family: "My family"
        case .wellBeing: "My well-being"
        case .money: "To save money"
        case .child: "To have a child"
        case .freedom: "My freedom"
        }
    }

    var symbol: String {
        switch self {
        case .health: "heart"
        case .family: "figure.2.and.child.holdinghands"
        case .wellBeing: "sun.max"
        case .money: "banknote"
        case .child: "stroller"
        case .freedom: "bird"
        }
    }
}
