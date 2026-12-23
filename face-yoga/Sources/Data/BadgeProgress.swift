import Foundation

/// Which badges are earned, worked out from what is stored on the phone.
enum BadgeProgress {
    static func earned(sessions: [WorkoutSession], hasPhoto: Bool) -> Set<String> {
        let stats = TrainingStats(sessions: sessions)
        var ids: Set<String> = []
        if !sessions.isEmpty { ids.formUnion([BadgesConfig.firstWorkout.id, BadgesConfig.firstDay.id]) }
        if stats.bestStreak >= 3 { ids.insert(BadgesConfig.streak3.id) }
        if stats.bestStreak >= 7 { ids.insert(BadgesConfig.streak7.id) }
        if hasPhoto { ids.insert(BadgesConfig.firstPhoto.id) }
        if sessions.count >= 10 { ids.insert(BadgesConfig.tenWorkouts.id) }
        return ids
    }
}
