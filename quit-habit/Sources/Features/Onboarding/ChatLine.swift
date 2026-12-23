import Foundation

/// One line of the guides' chat pages: who says it (no tag when nobody in particular does), an optional
/// bold first line, and the text, which may use **bold** for its key words.
struct ChatLine: Identifiable, Hashable {
    var speaker: ChatSpeaker?
    var title: String?
    let text: String

    var id: String { text }
}
