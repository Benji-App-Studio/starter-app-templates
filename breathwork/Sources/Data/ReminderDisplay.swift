@MainActor
extension Reminder {
    /// The breath it suggests, or "Your daily breath".
    var exerciseName: String {
        exerciseID.flatMap { Catalog.exercise($0) }?.name ?? "Your daily breath"
    }
}
