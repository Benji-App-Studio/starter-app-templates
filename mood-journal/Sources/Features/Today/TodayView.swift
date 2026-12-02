import SwiftData
import SwiftUI

/// Today: the week so far as seven dabs of paint, then slide to the mood (the whole page takes on a
/// faint wash of it), name what shaped it, write a line. Once saved, today's dab fills with the mood
/// and the day reads back as a page with the streak plant.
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
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        PageHeader(overline: DayKey.long(today), title: title(for: showsPage ? saved : nil))
                        WeekStrip(today: today, moods: weekMoods(today: today))
                    }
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
            .scrollEdgeEffectStyle(.hard, for: .top)
            .sensoryFeedback(.success, trigger: saved?.updatedAt)
            .background { MoodWash(mood: showsPage ? saved?.mood : editorWash).ignoresSafeArea() }
        }
    }

    private static let top = "today-top"

    private func title(for saved: CheckIn?) -> String {
        guard let saved else { return "How are you today?" }
        return "A \(saved.mood.label.lowercased()) day"
    }

    /// Saved moods for this week's days only.
    private func weekMoods(today: String) -> [String: Mood] {
        let week = Set(DayKey.week(of: today))
        return Dictionary(
            checkIns.filter { week.contains($0.day) }.map { ($0.day, $0.mood) },
            uniquingKeysWith: { first, _ in first }
        )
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
