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
    /// True once the name has been edited, so an empty name is flagged only after the person tried.
    @State private var nameTouched = false
    @State private var hitNameLimit = false
    @State private var saveError: String?
    @State private var prompt: ReminderPromptMode?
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
                if let saveError {
                    Section {
                        FormMessage(text: saveError, symbol: "exclamationmark.triangle.fill", isError: true)
                    }
                }

                Section {
                    TextField("Walk 20 minutes", text: $name)
                        .font(Theme.Typeface.body)
                        .focused($nameFocused)
                        .submitLabel(.done)
                        .onSubmit { nameFocused = false }
                        .onChange(of: name) { _, new in
                            nameChanged(new)
                        }
                } header: {
                    Text("Name")
                } footer: {
                    NameFooter(isEmpty: trimmedName.isEmpty, isFlagged: nameTouched, hitLimit: hitNameLimit, limit: Self.maxNameLength)
                }

                Section("Symbol") {
                    SymbolGrid(selection: $symbol)
                        .padding(.vertical, Theme.Spacing.xs)
                }

                Section {
                    RepeatPicker(days: $days)
                        .padding(.vertical, Theme.Spacing.xs)
                } header: {
                    Text("Repeat")
                } footer: {
                    if days.isEmpty {
                        FormMessage(text: "Pick at least one day to save the habit.", symbol: "calendar.badge.exclamationmark", isError: true)
                    }
                }

                Section {
                    Toggle("Remind me", isOn: $remindsMe.animation(Motion.step))
                    if remindsMe {
                        DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                        if !model.remindersEnabled {
                            Button("Turn on reminders", systemImage: "bell.badge", action: turnOnReminders)
                                .foregroundStyle(Theme.accent)
                        }
                    }
                } header: {
                    Text("Reminder")
                } footer: {
                    if remindsMe && !model.remindersEnabled {
                        Text("Reminders are off for the app, so this time will not notify you until you turn them on.")
                    }
                }
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .textCase(nil)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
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
            .sheet(item: $prompt) { mode in
                ReminderPromptSheet(mode: mode)
            }
            .animation(Motion.step, value: saveError)
        }
    }

    /// Keeps the name to the limit and says so when it is reached, instead of silently eating keys.
    private func nameChanged(_ new: String) {
        nameTouched = true
        if new.count > Self.maxNameLength {
            name = String(new.prefix(Self.maxNameLength))
            hitNameLimit = true
        } else {
            hitNameLimit = new.count == Self.maxNameLength && hitNameLimit
        }
    }

    private func turnOnReminders() {
        nameFocused = false
        Task { prompt = await ReminderSetup.begin(model: model, context: context) }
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
        do {
            try context.save()
        } catch {
            if case .new = target { context.delete(habit) }
            saveError = "The habit could not be saved. Try Save again; if it keeps failing, close and reopen \(AppConfig.name)."
            return
        }
        saveError = nil
        let plan = habit.reminderPlan
        let enabled = model.remindersEnabled
        Task { await ReminderScheduler.sync(plan, enabled: enabled) }
        dismiss()
    }
}
