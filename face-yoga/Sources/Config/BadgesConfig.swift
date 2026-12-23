import Foundation

enum BadgesConfig {
    static let firstWorkout = Badge(id: "first-workout", title: "First Routine", detail: "Finish your first routine", symbol: "1.circle.fill", medal: "badge-first-routine", tint: .blush)
    static let firstDay = Badge(id: "first-day", title: "First Active Day", detail: "Train on one day", symbol: "sun.max.fill", medal: "badge-first-day", tint: .sky)
    static let streak3 = Badge(id: "streak-3", title: "3-Day Streak", detail: "Train three days in a row", symbol: "flame.fill", medal: "badge-streak-3", tint: .peach)
    static let streak7 = Badge(id: "streak-7", title: "7-Day Streak", detail: "Train seven days in a row", symbol: "crown.fill", medal: "badge-streak-7", tint: .butter)
    static let firstPhoto = Badge(id: "first-photo", title: "First Photo", detail: "Take a progress photo", symbol: "camera.fill", medal: "badge-first-photo", tint: .sage)
    static let tenWorkouts = Badge(id: "ten-workouts", title: "Ten Routines", detail: "Finish ten routines", symbol: "star.fill", medal: "badge-ten-routines", tint: .butter)

    static let all = [firstWorkout, firstDay, streak3, streak7, firstPhoto, tenWorkouts]
}
