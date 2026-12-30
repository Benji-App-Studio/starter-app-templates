import SwiftUI

/// The cover behind `activitySheet`. It owns the space in which the tapped card and the page meet.
struct ActivitySheetModifier: ViewModifier {
    @Binding var sheet: ActivitySheet?
    @Namespace private var space

    func body(content: Content) -> some View {
        content
            .environment(\.zoomSpace, space)
            .fullScreenCover(item: $sheet) { item in
                page(item.page)
                    .toastHost()
                    .holdsStreak()
                    .zooms(from: item.source, in: space)
                    // These pages ask before they lose what was written, so a swipe must not close them.
                    .interactiveDismissDisabled()
            }
    }

    @ViewBuilder
    private func page(_ page: ActivitySheet.Page) -> some View {
        switch page {
        case .newMood(let day, let level): MoodEditorView(checkIn: nil, day: day, level: level)
        case .editMood(let checkIn): MoodEditorView(checkIn: checkIn, day: checkIn.date)
        case .newJournal(let kind, let day): GuidedJournalView(kind: kind, entry: nil, day: day)
        case .editJournal(let entry): GuidedJournalView(kind: entry.kind, entry: entry, day: entry.date)
        case .breathing(let task, let day): BreathingView(task: task, day: day)
        }
    }
}
