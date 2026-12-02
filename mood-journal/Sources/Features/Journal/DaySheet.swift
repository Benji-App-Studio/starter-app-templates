import SwiftData
import SwiftUI

/// A past (or present) day in a sheet: edit it, add it if it was missed, or remove it. Removing
/// hands the day back to the Journal, which offers Undo once the sheet has closed.
struct DaySheet: View {
    let day: String
    var onSaved: () -> Void = {}
    var onRemoved: (CheckInSnapshot) -> Void = { _ in }

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var matches: [CheckIn]
    @State private var wash: Mood?
    @State private var confirmsDelete = false

    init(route: DayRoute, onSaved: @escaping () -> Void = {}, onRemoved: @escaping (CheckInSnapshot) -> Void = { _ in }) {
        day = route.day
        self.onSaved = onSaved
        self.onRemoved = onRemoved
        let day = route.day
        _matches = Query(filter: #Predicate<CheckIn> { $0.day == day })
    }

    private var checkIn: CheckIn? { matches.first }

    var body: some View {
        VStack(spacing: 0) {
            DaySheetHeader(
                overline: checkIn == nil ? "Add a check-in" : "Edit check-in",
                title: DayKey.relative(day),
                canDelete: checkIn != nil,
                confirmsDelete: $confirmsDelete,
                onDelete: delete,
                onClose: { dismiss() }
            )
            ScrollViewReader { proxy in
                ScrollView {
                    Group {
                        if day <= DayKey.today {
                            CheckInEditor(
                                day: day,
                                existing: checkIn,
                                prompt: JournalConfig.prompt(forFocus: model.answer("focus")),
                                saveTitle: checkIn == nil ? "Save this day" : "Save changes",
                                wash: $wash,
                                onNoteFocus: { scrollToSave(proxy) },
                                onSaved: saved
                            )
                        } else {
                            Text("This day has not happened yet.")
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.md)
                    .padding(.bottom, Theme.Spacing.page)
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .background { MoodWash(mood: wash).ignoresSafeArea() }
        .presentationBackground(Theme.paper)
        .presentationCornerRadius(Theme.Radius.sheet)
    }

    private func saved() {
        onSaved()
        dismiss()
    }

    private func delete() {
        if let checkIn {
            onRemoved(context.removeCheckIn(checkIn))
        }
        dismiss()
    }

    private func scrollToSave(_ proxy: ScrollViewProxy) {
        Task {
            try? await Task.sleep(for: Motion.keyboardRise)
            withAnimation(Motion.step) { proxy.scrollTo(CheckInEditor.saveAnchor, anchor: .bottom) }
        }
    }
}
