import Foundation

/// The reading state picked in the book form. Picking neither box means "to read".
enum DraftStatus: Hashable {
    case toRead, reading, past
}
