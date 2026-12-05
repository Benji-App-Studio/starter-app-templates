import Foundation

/// A named group of lessons, e.g. "Firm Jawline: 3 lessons, 9 min".
struct Course: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let about: String
    let benefits: [String]
    let lessons: [Workout]
    var art: String
    var tint: Tint = .peach
    var isPro = false

    var minutes: Int { lessons.reduce(0) { $0 + $1.minutes } }

    var areas: [FaceArea] {
        let covered = Set(lessons.flatMap(\.areas))
        return FaceArea.allCases.filter(covered.contains)
    }
}
