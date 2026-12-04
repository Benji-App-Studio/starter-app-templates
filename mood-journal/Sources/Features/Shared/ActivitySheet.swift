import SwiftUI

/// What a routine task, a journal prompt card or a feed card opens.
enum ActivitySheet: Identifiable {
    case mood(CheckIn?)
    case journal(JournalKind, JournalEntry?)
    case breathing(RoutineTask?)

    var id: String {
        switch self {
        case .mood(let checkIn): "mood-\(checkIn?.id.uuidString ?? "new")"
        case .journal(let kind, let entry): "journal-\(kind.rawValue)-\(entry?.id.uuidString ?? "new")"
        case .breathing(let task): "breathing-\(task?.id.uuidString ?? "free")"
        }
    }
}

extension View {
    /// Presents the screen for an `ActivitySheet` as a full-screen cover.
    func activitySheet(_ sheet: Binding<ActivitySheet?>) -> some View {
        fullScreenCover(item: sheet) { item in
            Group {
                switch item {
                case .mood(let checkIn): MoodEditorView(checkIn: checkIn)
                case .journal(let kind, let entry): GuidedJournalView(kind: kind, entry: entry)
                case .breathing(let task): BreathingView(task: task)
                }
            }
            .toastHost()
        }
    }
}
