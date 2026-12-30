import SwiftUI

/// What a routine task, a journal prompt card, a mood face or a feed card opens. New entries carry
/// the day they belong to, so a task opened on yesterday's page writes to yesterday.
enum ActivitySheet: Identifiable {
    /// `level` is a `Mood` raw value picked before the card opened (Home's five faces).
    case newMood(day: Date, level: Int?)
    case editMood(CheckIn)
    case newJournal(JournalKind, day: Date)
    case editJournal(JournalEntry)
    case breathing(RoutineTask?, day: Date)

    var id: String {
        switch self {
        case .newMood: "mood-new"
        case .editMood(let checkIn): "mood-\(checkIn.id.uuidString)"
        case .newJournal(let kind, _): "journal-\(kind.rawValue)"
        case .editJournal(let entry): "journal-\(entry.id.uuidString)"
        case .breathing(let task, _): "breathing-\(task?.id.uuidString ?? "free")"
        }
    }
}

extension View {
    /// Presents the screen for an `ActivitySheet` as a full-screen cover.
    func activitySheet(_ sheet: Binding<ActivitySheet?>) -> some View {
        fullScreenCover(item: sheet) { item in
            Group {
                switch item {
                case .newMood(let day, let level): MoodEditorView(checkIn: nil, day: day, level: level)
                case .editMood(let checkIn): MoodEditorView(checkIn: checkIn, day: checkIn.date)
                case .newJournal(let kind, let day): GuidedJournalView(kind: kind, entry: nil, day: day)
                case .editJournal(let entry): GuidedJournalView(kind: entry.kind, entry: entry, day: entry.date)
                case .breathing(let task, let day): BreathingView(task: task, day: day)
                }
            }
            .toastHost()
        }
    }
}
