import Foundation

/// What the daily note asks, set by the onboarding `focus` answer.
struct NotePrompt: Sendable {
    /// Which note type is pre-selected on a new check-in.
    let defaultKind: NoteKind
    /// Placeholder for a free-writing note.
    let free: String
    /// Placeholder for a gratitude note.
    let gratitude: String
    /// One line that names the plan on the last onboarding step.
    let planLine: String

    func placeholder(for kind: NoteKind) -> String {
        kind == .gratitude ? gratitude : free
    }
}
