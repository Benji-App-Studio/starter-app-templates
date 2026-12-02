import SwiftData
import SwiftUI

/// Add or edit a habit: name, symbol, repeat days and reminder. A sheet over the tabs.
struct HabitEditorView: View {
    let target: EditorTarget

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var symbol: String
    @State private var days: Set<Int>
    @State private var remindsMe: Bool
    @State private var reminderTime: Date
    @FocusState private var nameFocused: Bool

    private static let maxNameLength = 40

    init(target: EditorTarget, defaultReminder: ClockTime) {
        self.target = target
        let habit: Habit? = if case .edit(let habit) = target { habit } else { nil }
        _name = State(initialValue: habit?.name ?? "")
        _symbol = State(initialValue: habit?.symbol ?? HabitSymbols.all[0].id)
        _days = State(initialValue: habit?.daySet ?? Weekdays.everyDay)
        _remindsMe = State(initialValue: habit.map { $0.reminder != nil } ?? true)
        _reminderTime = State(initialValue: (habit?.reminder ?? defaultReminder).date())
    }

    private var isNew: Bool {
        if case .new = target { true } else { false }
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSave: Bool {
        !trimmedName.isEmpty && !days.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Walk 20 minutes", text: $name)
                        .font(Theme.Typeface.body)
                        .focused($nameFocused)
                        .submitLabel(.done)
                        .onChange(of: name) { _, new in
                            if new.count > Self.maxNameLength {
                                name = String(new.prefix(Self.maxNameLength))
                            }
                        }
                }

                Section("Symbol") {
                    SymbolGrid(selection: $symbol)
                        .padding(.vertical, Theme.Spacing.xs)
                }

                Section("Repeat") {
                    RepeatPicker(days: $days)
                        .padding(.vertical, Theme.Spacing.xs)
                }

                Section {
                    Toggle("Remind me", isOn: $remindsMe.animation(Motion.step))
                    if remindsMe {
                        DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    }
                } header: {
                    Text("Reminder")
                } footer: {
                    if remindsMe && !model.remindersEnabled {
                        Text("Reminders are off for the app. Turn them on in Settings to be notified at this time.")
                    }
                }
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .textCase(nil)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle(isNew ? "New habit" : "Edit habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(!canSave)
                }
            }
            .onAppear {
                if isNew { nameFocused = true }
            }
        }
    }

    private func save() {
        guard canSave else { return }
        let reminder = remindsMe ? ClockTime(date: reminderTime) : nil
        let habit: Habit
        switch target {
        case .new:
            habit = Habit(name: trimmedName, symbol: symbol, days: days, reminder: reminder)
            context.insert(habit)
        case .edit(let existing):
            existing.name = trimmedName
            existing.symbol = symbol
            existing.daySet = days
            existing.reminder = reminder
            habit = existing
        }
        try? context.save()
        let plan = habit.reminderPlan
        let enabled = model.remindersEnabled
        Task { await ReminderScheduler.sync(plan, enabled: enabled) }
        dismiss()
    }
}
