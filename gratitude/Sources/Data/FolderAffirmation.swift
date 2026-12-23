import Foundation
import SwiftData

/// One affirmation in a folder: its words, card colours, an optional photo and an optional recording.
@Model
final class FolderAffirmation {
    var text: String
    var createdAt: Date
    /// 0xRRGGBB for the card background and the words. The default background is `Theme.Card.all[0]`.
    var background: Int
    var foreground: Int
    @Attribute(.externalStorage) var photo: Data?
    /// File name of the person's own recording in `VoiceStore.folder`.
    var voiceFile: String?
    var folder: AffirmationFolder?

    init(text: String, background: Int = 0x4B3A8F, foreground: Int = 0xFFFFFF) {
        self.text = text
        self.createdAt = .now
        self.background = background
        self.foreground = foreground
    }
}
