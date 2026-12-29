import SwiftUI

extension RoomStore {
    /// A tag's colour by its place in the list. A tag that was taken off the list turns plum.
    func color(of tag: String) -> Color {
        guard let index = state.tags.firstIndex(of: tag) else { return Theme.inkSoft }
        return Theme.tags[index % Theme.tags.count]
    }
}
