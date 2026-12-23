import Foundation

/// Where a game sits in the daily workout, for "Next game 2 of 4".
struct WorkoutStep: Equatable {
    let index: Int
    let total: Int

    var isLast: Bool { index == total - 1 }
}
