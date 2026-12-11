import Foundation

/// The Filters sheet's choices. Empty sets mean "any".
struct ClassFilter: Equatable {
    var lengths: Set<ClassLength> = []
    var difficulties: Set<Int> = []
    var equipment: Set<Equipment> = []
    var areas: Set<BodyArea> = []

    /// For the badge on the filter button.
    var count: Int { lengths.count + difficulties.count + equipment.count + areas.count }

    var isActive: Bool { count > 0 }

    func matches(_ item: StretchClass) -> Bool {
        (lengths.isEmpty || lengths.contains(item.length))
            && (difficulties.isEmpty || difficulties.contains(item.difficulty))
            && (equipment.isEmpty || !equipment.isDisjoint(with: item.props))
            && (areas.isEmpty || areas.contains(item.focus) || item.poses.contains { areas.contains($0.area) })
    }
}
