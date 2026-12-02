import Foundation

/// What the day's line is: a gratitude line or free writing. Changes the prompt, not the storage.
enum NoteKind: String, CaseIterable, Identifiable, Sendable {
    case gratitude
    case free

    var id: String { rawValue }

    /// The switch label above the note field.
    var title: String {
        switch self {
        case .gratitude: "Grateful for"
        case .free: "On my mind"
        }
    }
}
