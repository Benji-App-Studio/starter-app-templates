import Foundation

/// The two sheets the timer opens from its toolbar.
enum MainSheet: String, Identifiable {
    case history, settings

    var id: String { rawValue }
}
