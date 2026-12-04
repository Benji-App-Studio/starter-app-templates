import Foundation

/// The average mood of one bucket (a day, or a month for the year view).
struct MoodPoint: Identifiable {
    let date: Date
    let average: Double

    var id: Date { date }
}
