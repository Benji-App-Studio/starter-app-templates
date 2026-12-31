import Foundation

/// A study session about to start: its first cards, and where to find more when they are done.
struct StudyLaunch: Identifiable {
    let id = UUID()
    let cards: [Card]
    let scope: StudyScope
}
