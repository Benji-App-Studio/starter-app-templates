import Foundation

/// What the player was asked to run. Setting `AppModel.launch` opens the player.
struct WorkoutLaunch: Identifiable, Hashable {
    let id = UUID()
    let workout: Workout
    let moves: [Move]
    let rounds: Int
    let timing: WorkoutTiming
    let partner: Partner
}
