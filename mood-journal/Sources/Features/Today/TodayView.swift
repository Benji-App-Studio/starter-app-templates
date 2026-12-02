import SwiftData
import SwiftUI

/// Today: slide to the mood (the whole page takes on a faint wash of it), name what shaped it,
/// write a line. Once saved, the day reads back as a page with the streak plant.
struct TodayView: View {
    @Binding var tab: AppTab

    @Environment(AppModel.self) private var model
    @Query(sort: \CheckIn.day) private var checkIns: [CheckIn]
    @State private var isEditing = false
    @State private var editorWash: Mood?

    var body: some View {
        let today = DayKey.today
        let saved = checkIns.first { $0.day == today }
        let showsPage = saved != nil && !isEditing
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    PageHeader(overline: DayKey.long(today), title: title(for: showsPage ? saved : nil))
                    if let saved, showsPage {
                        SavedDayView(
                            checkIn: saved,
                            streak: Streak.current(days: Set(checkIns.map(\.day)), today: today),
                            hasDraft: DraftStore.draft(for: today) != nil,
                            onEdit: edit,
                            onSeeYear: { tab = .journal }
                        )
                        .transition(.opacity)
                    } else {
                        CheckInEditor(
                            day: today,
                            existing: saved,
                            prompt: JournalConfig.prompt(forFocus: model.answer("focus")),
                            saveTitle: saved == nil ? "Save today" : "Save changes",
                            wash: $editorWash,
                            onNoteFocus: { scrollToSave(proxy) },
                            onSaved: { finishEditing(proxy) }
                        )
                        .id(saved?.updatedAt)
                        .transition(.opacity)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.page)
                .id(Self.top)
            }
            .scrollDismissesKeyboard(.interactively)
            .sensoryFeedback(.success, trigger: saved?.updatedAt)
            .background { MoodWash(mood: showsPage ? saved?.mood : editorWash).ignoresSafeArea() }
        }
    }

    private static let top = "today-top"

    private func title(for saved: CheckIn?) -> String {
        guard let saved else { return "How are you today?" }
        return "A \(saved.mood.label.lowercased()) day"
    }

    private func edit() {
        withAnimation(Motion.step) { isEditing = true }
    }

    private func finishEditing(_ proxy: ScrollViewProxy) {
        withAnimation(Motion.step) {
            isEditing = false
            proxy.scrollTo(Self.top, anchor: .top)
        }
    }

    /// Lets the keyboard finish rising, then brings the note and Save above it.
    private func scrollToSave(_ proxy: ScrollViewProxy) {
        Task {
            try? await Task.sleep(for: Motion.keyboardRise)
            withAnimation(Motion.step) { proxy.scrollTo(CheckInEditor.saveAnchor, anchor: .bottom) }
        }
    }
}
