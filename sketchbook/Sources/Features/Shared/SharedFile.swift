import Foundation

/// A file waiting to go out through the share sheet.
struct SharedFile: Identifiable {
    let url: URL
    var id: URL { url }
}
