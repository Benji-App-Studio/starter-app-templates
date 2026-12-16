import SwiftData
import SwiftUI

/// One habit up close: a page washed in the habit's color with the big ring (faint −/+ inside it),
/// reset · Add · check underneath; Memo and Stat sit along the bottom and open sheets. Add opens
/// the tinted keypad.
struct HabitPageView: View {
    @Bindable var habit: Habit
    let day: Date

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    /// The Memo or Stat sheet, opened from the two buttons at the bottom.
    @State private var sheet: HabitPageTab?
    @State private var editing = false
    @State private var adding = false
    @State private var confirmingDelete = false
    /// Delete and archive wait until the page has gone, so it never draws a habit that is gone.
    @State private var deleteOnLeave = false
    @State private var archiveOnLeave = false

    private var value: Int { habit.value(on: day) }

    var body: some View {
        VStack(spacing: Theme.Spacing.xxl) {
            Spacer(minLength: 0)
            GaugeRing(habit: habit, value: value) {
                HabitActions.step(habit, by: $0, on: day, in: context)
            }
            actions
            Spacer(minLength: 0)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom, spacing: 0) { pageTabs }
        .background {
            LinearGradient(colors: [habit.color.fill, Theme.background], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: Theme.Spacing.xs) {
                    Image(habit.icon).resizable().scaledToFit()
                        .frame(width: Theme.Size.moodFaceSmall, height: Theme.Size.moodFaceSmall)
                    Text(habit.name).font(Theme.Typeface.heading).foregroundStyle(Theme.ink).lineLimit(1)
                }
                .accessibilityElement(children: .combine)
            }
            ToolbarItem(placement: .topBarTrailing) { menu }
        }
        .sheet(isPresented: $editing) {
            NavigationStack { HabitEditorView(habit: habit) }
        }
        .sheet(item: $sheet) { tab in
            NavigationStack {
                ScrollView {
                    Group {
                        switch tab {
                        case .memo: MemoSection(habit: habit, day: day)
                        case .stat: HabitStatSection(habit: habit)
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.xl)
                }
                .scrollDismissesKeyboard(.interactively)
                .background(Theme.background)
                .navigationTitle(tab == .memo ? "Memos" : habit.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Close", systemImage: "xmark") { sheet = nil }
                    }
                }
            }
            .presentationDetents(tab == .memo ? [.medium, .large] : [.large])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $adding) {
            AmountKeypad(habit: habit) { HabitActions.step(habit, by: $0, on: day, in: context) }
        }
        // The one stepper read: more is increase, less is decrease, reaching the goal is success.
        .sensoryFeedback(trigger: PageLog(value: value, met: habit.isMet(on: day))) { old, new in
            if !old.met && new.met { return .success }
            if new.value > old.value { return .increase }
            return new.value < old.value ? .decrease : nil
        }
        .sensoryFeedback(.selection, trigger: sheet)
        .sensoryFeedback(.warning, trigger: confirmingDelete) { _, showing in showing }
        .confirmationDialog("Delete \(habit.name)?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete habit", role: .destructive) {
                deleteOnLeave = true
                dismiss()
            }
        } message: {
            Text("Its history goes too. This cannot be undone.")
        }
        .onDisappear {
            if deleteOnLeave {
                HabitActions.delete(habit, in: context)
            } else if archiveOnLeave {
                HabitActions.setArchived(true, for: habit, remindersEnabled: model.remindersEnabled, in: context)
            }
        }
    }

    /// Reset and check as soft circles in the habit's tint either side of a solid Add pill.
    private var actions: some View {
        let met = habit.isMet(on: day)
        return HStack(spacing: Theme.Spacing.xl) {
            tintedCircle(symbol: "arrow.counterclockwise", label: "Reset today", filled: false) {
                HabitActions.setValue(0, for: habit, on: day, in: context)
            }
            .disabled(value == 0 && !habit.isSkipped(on: day))
            Button { adding = true } label: {
                Text("Add")
                    .font(Theme.Typeface.button)
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: Theme.Size.addPill, height: Theme.Size.tapTarget)
                    .background(habit.color.solid, in: .capsule)
                    .shadow(color: habit.color.solid.opacity(0.3), radius: 8, y: 4)
            }
            .buttonStyle(PressStyle())
            .accessibilityHint("Opens a keypad to add an amount")
            tintedCircle(symbol: "checkmark", label: met ? "Mark not done" : "Mark done", filled: met) {
                HabitActions.toggleDone(habit, on: day, in: context)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func tintedCircle(symbol: String, label: String, filled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: Theme.Size.tapTarget * 0.38, weight: .bold))
                .foregroundStyle(filled ? Theme.onAccent : habit.color.solid)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(filled ? habit.color.solid : habit.color.tint, in: .circle)
                .overlay(Circle().stroke(habit.color.solid.opacity(filled ? 0 : 0.2), lineWidth: Theme.Line.hairline))
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    /// Memo and Stat as two quiet icon buttons along the bottom edge, each opening its sheet.
    private var pageTabs: some View {
        HStack(spacing: 0) {
            ForEach(HabitPageTab.allCases) { tab in
                Button { sheet = tab } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(systemName: tab == .memo ? "note.text" : "chart.bar.fill")
                            .font(.system(size: Theme.Size.tabIcon))
                            .foregroundStyle(habit.color.solid)
                            .frame(width: Theme.Size.tapTarget, height: Theme.Size.cardButton)
                            .background(habit.color.tint, in: .rect(cornerRadius: Theme.Radius.small))
                        Text(tab.title)
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.secondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(tab.title)
                .accessibilityHint(tab == .memo ? "Opens your memos" : "Opens this habit's stats")
            }
        }
        .padding(.horizontal, Theme.Spacing.xxl)
        .padding(.vertical, Theme.Spacing.xs)
    }

    private var menu: some View {
        Menu {
            Button("Edit", systemImage: "pencil") { editing = true }
            Button(habit.isSkipped(on: day) ? "Undo skip" : "Skip today", systemImage: "forward.end") {
                HabitActions.toggleSkip(habit, on: day, in: context)
            }
            Button(habit.isHidden ? "Unhide" : "Hide", systemImage: habit.isHidden ? "eye" : "eye.slash") {
                HabitActions.setHidden(!habit.isHidden, for: habit, in: context)
            }
            Button("Archive", systemImage: "archivebox") {
                archiveOnLeave = true
                dismiss()
            }
            Button("Delete", systemImage: "trash", role: .destructive) { confirmingDelete = true }
        } label: {
            Image(systemName: "ellipsis")
                .font(Theme.Typeface.bodyStrong)
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .accessibilityLabel("More")
    }
}

/// What the habit page watches to pick its stepper haptic.
private struct PageLog: Equatable {
    let value: Int
    let met: Bool
}
