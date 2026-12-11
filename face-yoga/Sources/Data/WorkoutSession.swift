import Foundation
import SwiftData

/// One finished routine.
@Model
final class WorkoutSession {
    var date: Date
    var workoutID: String
    var title: String
    var exerciseCount: Int
    var seconds: Int
    /// `FaceArea` raw values, comma separated.
    var areasRaw: String
    /// 1–3 from the "How do you feel?" row, if answered.
    var feeling: Int?

    init(date: Date = .now, workoutID: String, title: String, exerciseCount: Int, seconds: Int, areas: [FaceArea]) {
        self.date = date
        self.workoutID = workoutID
        self.title = title
        self.exerciseCount = exerciseCount
        self.seconds = seconds
        areasRaw = areas.map(\.rawValue).joined(separator: ",")
    }

    var areas: [FaceArea] {
        areasRaw.split(separator: ",").compactMap { FaceArea(rawValue: String($0)) }
    }
}
