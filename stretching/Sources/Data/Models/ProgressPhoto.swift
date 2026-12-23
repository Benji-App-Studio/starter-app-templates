import Foundation
import SwiftData

/// A progress photo from the camera or the photo library. The image stays on this iPhone, outside
/// the database file.
@Model
final class ProgressPhoto {
    var id = UUID()
    var takenAt = Date.now
    @Attribute(.externalStorage) var imageData = Data()

    init(imageData: Data, takenAt: Date = .now) {
        self.imageData = imageData
        self.takenAt = takenAt
    }
}
