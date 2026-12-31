import Foundation

/// The short note over the tab bar after a one-tap action, with its one way back: undo a delete, or
/// correct a timer that was just stopped.
struct PillNote: Identifiable {
    enum Action {
        case restore(LogDraft)
        case open(UUID)
    }

    let id = UUID()
    let text: String
    let action: Action

    var actionTitle: String {
        switch action {
        case .restore: "Undo"
        case .open: "Edit"
        }
    }
}
