import Foundation
import SwiftData

/// A photo in the dog's Moments, with a caption.
@Model
final class Moment {
    var date: Date
    var caption: String
    @Attribute(.externalStorage) var photo: Data

    init(date: Date = .now, caption: String, photo: Data) {
        self.date = date
        self.caption = caption
        self.photo = photo
    }
}
