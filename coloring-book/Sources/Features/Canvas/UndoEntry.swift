import Foundation

/// The pixels a change replaced: enough to put that part of the page back.
struct UndoEntry {
    let rect: PixelRect
    let bytes: Data
}
