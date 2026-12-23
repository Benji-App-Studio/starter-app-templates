@MainActor
extension Reminder {
    /// The suggested exercise's name, or "Daily breath".
    var exerciseName: String {
        exerciseID.flatMap { Catalog.exercise($0) }?.name ?? "Daily breath"
    }
}
