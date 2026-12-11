import Foundation
import SwiftData

/// One photo on a vision board, with an optional caption.
@Model
final class VisionPhoto {
    @Attribute(.externalStorage) var data: Data
    var caption: String
    var order: Int
    var section: VisionSection?

    init(data: Data, caption: String = "", order: Int) {
        self.data = data
        self.caption = caption
        self.order = order
    }
}
