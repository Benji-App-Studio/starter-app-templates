import Foundation

/// One sheet with all its ink: whose it is, which number, and the day it was finished.
struct FinishedSheet: Identifiable, Hashable {
    let habitID: UUID
    let habitName: String
    let sheet: PrintSheet
    /// 1 for the habit's first print.
    let number: Int
    let day: Day

    var id: String { "\(habitID.uuidString)-\(number)" }
}
