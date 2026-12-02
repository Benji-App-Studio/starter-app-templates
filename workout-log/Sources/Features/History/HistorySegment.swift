import Foundation

enum HistorySegment: String, CaseIterable, Identifiable {
    case workouts = "Workouts"
    case records = "Records"

    var id: String { rawValue }
}
