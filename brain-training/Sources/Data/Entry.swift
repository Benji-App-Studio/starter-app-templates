import Foundation
import SwiftData

/// Example table. A niche replaces it with its own models and registers them in `BrightwitApp`.
@Model
final class Entry {
    var text: String
    var createdAt: Date

    init(text: String, createdAt: Date = .now) {
        self.text = text
        self.createdAt = createdAt
    }
}
