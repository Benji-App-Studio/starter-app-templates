import SwiftData
import SwiftUI

/// One habit up close: a tinted page with the big ring and −/+ steppers, a row with reset, Add and
/// the check, then Memo and Stat underneath.
struct HabitPageView: View {
    @Bindable var habit: Habit
    let day: Date

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var tab: HabitPageTab = .stat
    @State private var editing = false
    @State private var adding = false
    @State private var amount = ""
    @State private var confirmingDelete = false
    /// Delete and archive wait until the page has gone, so it never draws a habit that is gone.
    @State private var deleteOnLeave = false
    @State private var archiveOnLeave = false

    private var value: Int { habit.value(on: day) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                HStack(spacing: Theme.Spacing.md) {
                    CircleIconButton(symbol: "minus", label: "One less") {
                        HabitActions.step(habit, by: -1, on: day, in: context)
                    }
                    .disabled(value == 0)
                    GaugeRing(habit: habit, value: value)
                    CircleIconButton(symbol: "plus", label: "One more") {
                        HabitActions.step(habit, by: 1, on: day, in: context)
                    }
                }
                .padding(.top, Theme.Spacing.md)

                actions

                Picker("Section", selection: $tab) {
                    ForEach(HabitPageTab.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)

                Group {
                    switch tab {
                    case .memo: MemoSection(habit: habit, day: day)
                    case .stat: HabitStatSection(habit: habit)
                    }
                }
                .transition(.opacity)
                .animation(Motion.quick, value: tab)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Size.moodButton + Theme.Spacing.xxl)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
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
        .alert("Add amount", isPresented: $adding) {
            TextField("Amount", text: $amount).keyboardType(.numberPad)
            Button("Add") {
                HabitActions.step(habit, by: Int(amount) ?? 0, on: day, in: context)
                amount = ""
            }
            Button("Cancel", role: .cancel) { amount = "" }
        } message: {
            Text(habit.unit.isEmpty ? "How many to add?" : "How many \(habit.unit) to add?")
        }
        // The one stepper read: more is increase, less is decrease, reaching the goal is success.
        .sensoryFeedback(trigger: PageLog(value: value, met: habit.isMet(on: day))) { old, new in
            if !old.met && new.met { return .success }
            if new.value > old.value { return .increase }
            return new.value < old.value ? .decrease : nil
        }
        .sensoryFeedback(.selection, trigger: tab)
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

    private var actions: some View {
        HStack(spacing: Theme.Spacing.md) {
            CircleIconButton(symbol: "arrow.counterclockwise", label: "Reset today") {
                HabitActions.setValue(0, for: habit, on: day, in: context)
            }
            Button { adding = true } label: {
                Text("Add")
                    .font(Theme.Typeface.button)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget + Theme.Spacing.xxs)
                    .background(Theme.surface, in: .capsule)
            }
            .buttonStyle(PressStyle())
            CircleIconButton(symbol: "checkmark", label: habit.isMet(on: day) ? "Mark not done" : "Mark done", filled: habit.isMet(on: day)) {
                HabitActions.toggleDone(habit, on: day, in: context)
            }
        }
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
