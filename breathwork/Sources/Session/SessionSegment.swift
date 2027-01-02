/// One exercise inside a session, played for a whole number of cycles.
struct SessionSegment: Hashable, Sendable {
    let exercise: Exercise
    let cycles: Int

    var seconds: Double { exercise.cycle * Double(cycles) }

    /// Enough whole cycles to fill `minutes`, so a session always ends on a breath out.
    init(exercise: Exercise, minutes: Int) {
        self.exercise = exercise
        cycles = max(1, Int((Double(minutes * 60) / exercise.cycle).rounded()))
    }

    init(exercise: Exercise, cycles: Int) {
        self.exercise = exercise
        self.cycles = cycles
    }
}
