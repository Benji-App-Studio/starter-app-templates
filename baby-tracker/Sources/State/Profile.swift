import Foundation

/// Who a dashboard belongs to: one of the babies, or the parent (postpartum tracking).
enum Profile: Hashable {
    case baby(Baby)
    case parent

    /// The fixed id parent entries are saved under.
    static let parentID = UUID(uuidString: "00000000-0000-0000-0000-0000000000AA")!

    var id: UUID {
        switch self {
        case .baby(let baby): baby.id
        case .parent: Self.parentID
        }
    }

    var isParent: Bool { self == .parent }

    /// Picks the selected profile among the babies, falling back to the first baby.
    static func resolve(_ selected: UUID?, babies: [Baby], tracksPostpartum: Bool) -> Profile {
        if selected == parentID, tracksPostpartum { return .parent }
        if let baby = babies.first(where: { $0.id == selected }) ?? babies.first { return .baby(baby) }
        return .parent
    }
}
