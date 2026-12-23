import Foundation

/// A file handed to the share sheet.
struct SharedFile: Identifiable {
    let url: URL

    var id: URL { url }
}
