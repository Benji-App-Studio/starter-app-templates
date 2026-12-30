import SwiftUI

/// What a routine task, a journal prompt card, a mood face or a feed card opens, and the card it grows
/// out of. New entries carry the day they belong to, so a task opened on yesterday's page writes to
/// yesterday.
struct ActivitySheet: Identifiable {
    enum Page {
        /// `level` is a `Mood` raw value picked before the card opened (Home's five faces).
        case newMood(day: Date, level: Int?)
        case editMood(CheckIn)
        case newJournal(JournalKind, day: Date)
        case editJournal(JournalEntry)
        case breathing(RoutineTask?, day: Date)
    }

    let page: Page
    /// The `zoomSource` id of the thing that was tapped.
    let source: String

    var id: String { source }

    static func row(_ task: RoutineTask) -> String { "row-\(task.id.uuidString)" }
    static func face(_ level: Int) -> String { "face-\(level)" }
    static func prompt(_ kind: JournalKind?) -> String { "prompt-\(kind?.rawValue ?? "mood")" }
    static func entry(_ id: UUID) -> String { "entry-\(id.uuidString)" }
    static let breatheCard = "breathe"
}

extension View {
    /// Presents the screen for an `ActivitySheet` as a full-screen cover that grows out of its source.
    func activitySheet(_ sheet: Binding<ActivitySheet?>) -> some View {
        modifier(ActivitySheetModifier(sheet: sheet))
    }
}
