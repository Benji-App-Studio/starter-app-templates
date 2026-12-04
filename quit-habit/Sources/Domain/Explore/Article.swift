import Foundation

/// An Explore article. Text is written for this app; it talks about routines, money and habits.
nonisolated struct Article: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let minutes: Int
    let art: Art
    let paragraphs: [String]
}
