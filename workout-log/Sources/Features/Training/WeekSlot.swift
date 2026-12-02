import Foundation

/// One row of Home's week table: a session done this week, or a session still to do with the
/// routine the rotation puts there. Numbered like sets.
struct WeekSlot: Identifiable {
    enum Kind {
        case done(Workout)
        /// Nil when there are no routines: the slot starts an empty workout.
        case pending(Routine?)
    }

    let number: Int
    let kind: Kind
    /// A done session past the weekly goal.
    var isBonus = false
    /// The first pending slot: the one to start now.
    var isNext = false

    var id: Int { number }
}
