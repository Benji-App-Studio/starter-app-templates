import Foundation
import SwiftData

/// One piece in My Work. The pixels live on disk in `WorkStore` under `id`; this row is what lists show.
@Model
final class Artwork {
    var id: UUID
    /// A bundled page id, or `ColoringPage.importedID` / `ColoringPage.blankID`.
    var pageID: String
    var title: String
    var createdAt: Date
    var updatedAt: Date
    /// Set from the finish screen. Shown under the Finished tab in My Work.
    var isFinished: Bool
    /// Line color as 0xRRGGBB.
    var outlineHex: Int
    /// Raised on every save so thumbnails refresh.
    var revision: Int

    init(pageID: String, title: String, createdAt: Date = .now) {
        id = UUID()
        self.pageID = pageID
        self.title = title
        self.createdAt = createdAt
        updatedAt = createdAt
        isFinished = false
        outlineHex = Int(Paint.black.hex)
        revision = 0
    }

    var outline: Paint { Paint(hex: UInt32(outlineHex)) }
}
