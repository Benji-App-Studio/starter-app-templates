import Observation
import SwiftData

/// Which tab is showing, whether the live workout is on screen, and its rest timer. Home and Routines
/// start a workout through `begin`; the full-screen cover in `MainView` follows `showsWorkout`. The
/// rest timer lives here rather than in the cover, so leaving the workout for later keeps it running.
/// Not persisted: an unfinished workout stays in SwiftData and Home offers to resume it.
@Observable
final class Navigator {
    var tab = AppTab.home
    var showsWorkout = false
    /// The paywall as a sheet, opened by a locked Pro feature inside the app.
    var showsPaywall = false
    /// The Good Hustle summary of the workout just finished; set by the workout cover, shown by `WorkoutCover`.
    var finishedWorkoutID: PersistentIdentifier?
    /// Set when the workout that earns the App Store rating question closes; `MainView` asks.
    var asksForReview = false
    let rest = RestTimer()

    /// Starts a workout from a routine (or empty) and opens it. When another one is still open,
    /// nothing starts and the caller asks the user what to do with it.
    func begin(_ routine: Routine?, in context: ModelContext) -> PendingStart? {
        if let active = WorkoutActions.active(in: context) {
            return PendingStart(routine: routine, activeName: active.name, activeChecked: active.completedSets.count)
        }
        rest.skip()
        WorkoutActions.start(routine, in: context)
        showsWorkout = true
        return nil
    }

    /// The user chose to throw the open workout away and start the new one.
    func replaceActive(with routine: Routine?, in context: ModelContext) {
        if let active = WorkoutActions.active(in: context) {
            WorkoutActions.delete(active, in: context)
        }
        rest.skip()
        WorkoutActions.start(routine, in: context)
        showsWorkout = true
    }
}
