import Foundation

extension Guide {
    /// The summary followed by the start of the first section, cut to three lines by the card.
    var excerpt: String {
        guard let first = sections.first else { return summary }
        return "\(summary) \(first.body)"
    }
}
