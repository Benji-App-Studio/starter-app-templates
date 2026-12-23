import Foundation

/// Today's workout: a fixed list of games for the day. Games in the areas picked during onboarding
/// come first; the rest rotate day by day. Only games the person can play are included.
enum WorkoutPlan {
    static func games(on date: Date, picked: Set<String>, length: Int, canPlay: (GameKind) -> Bool,
                      calendar: Calendar = .current) -> [GameKind] {
        let playable = GameKind.allCases.filter(canPlay)
        let focused = playable.filter { picked.contains($0.category.rawValue) }
        let others = playable.filter { !picked.contains($0.category.rawValue) }
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        let shift = others.isEmpty ? 0 : day % others.count
        let rotated = Array(others[shift...] + others[..<shift])
        var list = Array((focused + rotated).prefix(length))
        let start = list.isEmpty ? 0 : day % list.count
        list = Array(list[start...] + list[..<start])
        return list
    }
}
