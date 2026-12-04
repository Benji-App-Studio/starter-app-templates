import Foundation

/// One quest with its live progress. `id` carries the day or week, so a claimed daily quest comes back
/// the next day on its own.
struct Quest: Identifiable, Sendable {
    enum Period: Sendable { case daily, weekly, welcome }

    let id: String
    let period: Period
    let title: String
    let symbol: String
    let progress: Int
    let target: Int
    let coins: Int
    let xp: Int

    var isComplete: Bool { progress >= target }
    var fraction: Double { target > 0 ? min(Double(progress) / Double(target), 1) : 0 }
}
