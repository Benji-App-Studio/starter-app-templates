import Foundation
import SwiftData

/// A goal area on a board ("Travel", "Health") with its photos.
@Model
final class VisionSection {
    var name: String
    var order: Int
    var board: VisionBoard?
    @Relationship(deleteRule: .cascade, inverse: \VisionPhoto.section) var photos: [VisionPhoto] = []

    init(name: String, order: Int) {
        self.name = name
        self.order = order
    }

    var sortedPhotos: [VisionPhoto] {
        photos.sorted { $0.order < $1.order }
    }
}
