import SwiftData
import SwiftUI

/// The task sheet: icon, category and title, when it starts, how many times a day, and on which
/// days. Editing adds Delete Task.
struct TaskEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(ToastCenter.self) private var toasts
    let mode: TaskEditorMode
    /// Runs after a save, so Add New Task can close too.
    var saved: () -> Void = {}

    @State private var title = ""
    @State private var startDate = Date.now
    @State private var timesPerDay = 1
    @State private var daily = true
    @State private var days: Set<Int> = Set(1...7)
    @State private var picksDate = false
    @State private var confirmsDelete = false

    /// Monday first, as the chips read; values are Calendar weekdays (1 = Sunday).
    private let weekdays: [(label: String, value: Int)] = [("M", 2), ("T", 3), ("W", 4), ("T", 5), ("F", 6), ("S", 7), ("S", 1)]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: symbol)
                            .font(.title3)
                            .foregroundStyle(Theme.accent)
                            .frame(width: Theme.Size.icon, height: Theme.Size.icon)
                            .background(Theme.accent.opacity(0.12), in: .circle)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(category)
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                            if isCustom {
                                TextField("Task name", text: $title)
                                    .font(Theme.Typeface.headline)
                            } else {
                                Text(title)
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                            }
                        }
                    }
                }
                Section("Start on") {
                    Button {
                        withAnimation(Motion.quick) { picksDate.toggle() }
                    } label: {
                        HStack {
                            Text(startDate.formatted(date: .abbreviated, time: .omitted))
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .rotationEffect(.degrees(picksDate ? 180 : 0))
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                    if picksDate {
                        DatePicker("Start on", selection: $startDate, displayedComponents: .date)
                            .datePickerStyle(.wheel)
                            .labelsHidden()
                    }
                }
                Section("Repeat") {
                    Stepper(value: $timesPerDay, in: 1...RoutineConfig.maxTimesPerDay) {
                        HStack {
                            Text("Times Per Day")
                            Spacer()
                            Text("\(timesPerDay)")
                                .monospacedDigit()
                                .foregroundStyle(Theme.secondary)
                                .contentTransition(.numericText())
                        }
                    }
                }
                Section("Active days") {
                    Picker("Active days", selection: $daily) {
                        Text("Daily").tag(true)
                        Text("Custom").tag(false)
                    }
                    .pickerStyle(.segmented)
                    if !daily {
                        HStack(spacing: Theme.Spacing.xxs) {
                            ForEach(weekdays, id: \.value) { day in
                                let isOn = days.contains(day.value)
                                Button { toggle(day.value) } label: {
                                    Text(day.label)
                                        .font(Theme.Typeface.label)
                                        .foregroundStyle(isOn ? Theme.onPlum : Theme.ink)
                                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                                        .background(isOn ? Theme.plum : Theme.fill, in: .circle)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(DayMath.calendar.weekdaySymbols[day.value - 1])
                                .accessibilityAddTraits(isOn ? .isSelected : [])
                            }
                        }
                        .sensoryFeedback(.selection, trigger: days)
                    }
                }
                if mode.isEditing {
                    Section {
                        Button("Delete Task", role: .destructive) { confirmsDelete = true }
                    }
                }
            }
            .animation(Motion.quick, value: daily)
            .navigationTitle(mode.isEditing ? "Edit Task" : "New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(mode.isEditing ? "Save" : "Add", action: save)
                        .disabled(!canSave)
                }
            }
            .centeredDialog(isPresented: $confirmsDelete, title: "Delete this task?",
                            message: "It'll be removed from your routine, but your past progress stays saved.",
                            actions: [DialogAction(title: "Cancel", role: .cancel),
                                      DialogAction(title: "Delete", role: .destructive, action: delete)])
            .onAppear(perform: load)
        }
    }

    private var isCustom: Bool {
        switch mode {
        case .custom: true
        case .pick: false
        case .edit(let task): task.category == RoutineConfig.customCategory
        }
    }

    private var category: String {
        switch mode {
        case .pick(let pick): pick.category
        case .custom: RoutineConfig.customCategory
        case .edit(let task): task.category
        }
    }

    private var symbol: String {
        switch mode {
        case .pick(let pick): pick.symbol
        case .custom: RoutineConfig.customSymbol
        case .edit(let task): task.symbol
        }
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty && (daily || !days.isEmpty)
    }

    private func toggle(_ day: Int) {
        if days.contains(day) { days.remove(day) } else { days.insert(day) }
    }

    private func load() {
        switch mode {
        case .pick(let pick): title = pick.title
        case .custom(let text): title = text
        case .edit(let task):
            title = task.title
            startDate = task.startDate
            timesPerDay = task.timesPerDay
            days = Set(task.activeDays)
            daily = task.activeDays.count == 7
        }
    }

    private func save() {
        let activeDays = daily ? Array(1...7) : days.sorted()
        let name = title.trimmingCharacters(in: .whitespaces)
        switch mode {
        case .edit(let task):
            task.title = name
            task.startDate = startDate
            task.timesPerDay = timesPerDay
            task.activeDays = activeDays
            toasts.show("Changes Saved")
        case .pick(let pick):
            context.insert(RoutineTask(title: name, category: pick.category, action: pick.action, symbol: pick.symbol,
                                       startDate: startDate, timesPerDay: timesPerDay, activeDays: activeDays))
            toasts.show("Routine updated")
        case .custom:
            context.insert(RoutineTask(title: name, category: RoutineConfig.customCategory, action: .check,
                                       symbol: RoutineConfig.customSymbol, startDate: startDate,
                                       timesPerDay: timesPerDay, activeDays: activeDays))
            toasts.show("Routine updated")
        }
        dismiss()
        saved()
    }

    private func delete() {
        if case .edit(let task) = mode {
            RoutineLogger.delete(task, in: context)
            toasts.show("Routine updated")
        }
        dismiss()
    }
}
