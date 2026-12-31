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

    func matches(_ item: StretchClass, level: Level) -> Bool {
        (lengths.isEmpty || lengths.contains(ClassLength(minutes: item.minutes(at: level))))
            && (difficulties.isEmpty || difficulties.contains(item.difficulty))
            && (equipment.isEmpty || !equipment.isDisjoint(with: item.props))
            && (areas.isEmpty || worksOn(item))
    }

    /// A class counts for a body area when that is its focus, or when it is a full-body class
    /// with at least one pose for that area.
    private func worksOn(_ item: StretchClass) -> Bool {
        if areas.contains(item.focus) { return true }
        return item.focus == .fullBody && item.poses.contains { areas.contains($0.area) }
    }
}
