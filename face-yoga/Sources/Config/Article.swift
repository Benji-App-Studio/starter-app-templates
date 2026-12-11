import Foundation

/// A short read: a title, an optional cover and paragraphs. A paragraph that starts with "# " is
/// shown as a heading.
struct Article: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    var tag: String = "Skin Care"
    var art: String?
    var tint: Tint = .peach
    let paragraphs: [String]

    /// Reading time at about 200 words a minute, never less than one.
    var minutes: Int {
        max(1, paragraphs.reduce(0) { $0 + $1.split(separator: " ").count } / 200)
    }
}
