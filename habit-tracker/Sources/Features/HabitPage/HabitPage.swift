import SwiftData
import SwiftUI

/// One habit: its sheet, the open day, its numbers, its days and its earlier prints.
struct HabitPage: View {
    let habit: Habit

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var prints
    @State private var day = Day.today
    @State private var scroll = ScrollPosition(edge: .top)
    @State private var isEditing = false
    @State private var isDeleting = false
    /// Set before the delete, so the page does not read a habit that is gone.
    @State private var isGone = false

    var body: some View {
        ScrollView {
            if !isGone && !habit.isDeleted {
                let record = habit.record(today: model.today)
                let press = PressState(habit: habit, record: record, day: day, today: model.today, held: model.held(habit.id))
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    sheet(press)
                    title(press)
                    DayPanel(habit: habit, day: day) { select(model.today) }
                    HabitNumbers(stats: StreakMath.stats(for: record, today: model.today))
                    HabitDays(record: record, ink: habit.color.ink, today: model.today, selected: day, select: select)
                    EarlierPrints(habit: habit, days: InkMath.finishDays(record))
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
        }
        .scrollPosition($scroll)
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { menu } }
        .sheet(isPresented: $isEditing) { NavigationStack { HabitEditorView(habit: habit) } }
        .confirmationDialog("Delete \(habit.name)?", isPresented: $isDeleting, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: delete)
        } message: {
            Text("Its days, memos and prints go too. This cannot be undone.")
        }
        .onChange(of: model.today) { old, new in
            if day == old || day > new { day = new }
        }
        .sensoryFeedback(.warning, trigger: isDeleting) { _, new in new }
        .sensoryFeedback(.selection, trigger: day)
    }

    /// Opens a day and goes up to it: the sheet as it was, and the card to change it.
    private func select(_ next: Day) {
        withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) {
            day = next
            scroll.scrollTo(edge: .top)
        }
    }

    private func sheet(_ press: PressState) -> some View {
        PressView(sheet: press.sheet, days: press.days, scene: day.number)
            .opacity(habit.isSkipped(on: day) ? Theme.Opacity.skipped : 1)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { model.places.habits[habit.id] = $0 }
            .padding(Theme.Size.margin)
            .sheetOfPaper()
            .frame(maxWidth: Theme.Size.bigSheet)
            .frame(maxWidth: .infinity)
            .padding(.top, Theme.Spacing.xs)
    }

    private func title(_ press: PressState) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(habit.name)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text("\(press.spoken)\(habit.isArchived ? ", archived" : "")")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
            if !habit.note.isEmpty {
                Text(habit.note)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .padding(.top, Theme.Spacing.xxs)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var menu: some View {
        Menu("More", systemImage: "ellipsis") {
            Button("Edit", systemImage: "pencil") { isEditing = true }
            if !habit.isArchived {
                Button(habit.isSkipped(on: day) ? "Do not skip" : "Skip this day", systemImage: "forward.end") {
                    HabitActions.toggleSkip(habit, on: day, in: context)
                }
                Button(habit.isHidden ? "Show on Today" : "Hide on Today", systemImage: habit.isHidden ? "eye" : "eye.slash") {
                    HabitActions.setHidden(!habit.isHidden, for: habit, in: context)
                }
                Button("Archive", systemImage: "archivebox") {
                    HabitActions.setArchived(true, for: habit, today: model.today, in: context)
                    dismiss()
                }
            }
            Button("Delete", systemImage: "trash", role: .destructive) { isDeleting = true }
        }
        .tint(Theme.ink)
    }

    private func delete() {
        isGone = true
        dismiss()
        Task {
            // The page closes first; a deleted habit cannot be drawn.
            try? await Task.sleep(for: .milliseconds(500))
            HabitActions.delete(habit, in: context)
        }
    }
}
