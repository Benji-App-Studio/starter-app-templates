import Foundation
import SwiftData

/// A vision board: a name and sections of the person's own photos.
@Model
final class VisionBoard {
    var boardID: String
    var name: String
    var createdAt: Date
    @Relationship(deleteRule: .cascade, inverse: \VisionSection.board) var sections: [VisionSection] = []

    init(name: String) {
        self.boardID = UUID().uuidString
        self.name = name
        self.createdAt = .now
    }

    var sortedSections: [VisionSection] {
        sections.sorted { $0.order < $1.order }
    }

    var photoCount: Int {
        sections.reduce(0) { $0 + $1.photos.count }
    }
}
