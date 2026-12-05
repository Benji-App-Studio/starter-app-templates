import Foundation

struct CardFilter: Equatable {
    enum Activity: String, CaseIterable, Identifiable {
        case all = "All", active = "Active", frozen = "Frozen"
        var id: String { rawValue }
    }

    /// Empty means every status.
    var statuses: Set<LearningStatus> = []
    var activity: Activity = .all

    var isActive: Bool { !statuses.isEmpty || activity != .all }

    func includes(_ card: Card, algorithm: Algorithm) -> Bool {
        switch activity {
        case .active where card.isFrozen: return false
        case .frozen where !card.isFrozen: return false
        default: break
        }
        return statuses.isEmpty || statuses.contains(card.status(for: algorithm))
    }
}
