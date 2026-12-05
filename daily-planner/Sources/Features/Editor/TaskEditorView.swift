import SwiftData
import SwiftUI

/// New Task / Edit Task / Duplicate Task: what, when, how long, color, how often, alerts and
/// details, with the save button in the task's color.
struct TaskEditorView: View {
    let target: EditorTarget

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \PlannerTask.createdAt, order: .reverse) private var recent: [PlannerTask]

    @State private var draft = TaskDraft()
    @State private var loaded = false
    @State private var showsSymbols = false
    @State private var showsDuration = false
    @State private var showsAddAlert = false
    @State private var showsPaywall = false
    @State private var saves = 0
    @FocusState private var titleFocused: Bool

    var body: some View {
        let color = draft.color.color
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    titleField(color: color)
                    if draft.title.isEmpty && isNew {
                        suggestions
                    }
                    EditorSection(title: "When?", trailing: draft.inInbox ? nil : TimeText.range(start: draft.startMinute, duration: draft.duration)) {
                        Toggle(isOn: $draft.inInbox.animation(Motion.step)) {
                            Label("Keep in Inbox, no time yet", systemImage: "tray")
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                        }
                        .tint(color)
                        if !draft.inInbox {
                            DatePicker("Day", selection: $draft.day, displayedComponents: .date)
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                                .tint(color)
                            TimeWheel(minute: $draft.startMinute, duration: draft.duration, color: color, symbol: draft.symbol)
                                .transition(.opacity)
                        }
                    }
                    EditorSection(title: "How long?") {
                        DurationChips(duration: $draft.duration, color: color) { showsDuration = true }
                    }
                    EditorSection(title: "What color?") {
                        ColorDots(selection: $draft.color)
                    }
                    if !draft.inInbox {
                        EditorSection(title: "How often?", trailing: model.entitled ? nil : "Pro") {
                            RepeatPicker(selection: $draft.repeatRule, color: color, locked: !model.entitled) {
                                showsPaywall = true
                            }
                        }
                        alertsSection(color: color)
                    }
                    detailsSection
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollDismissesKeyboard(.immediately)
            .background(Theme.background)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HighlightTitle(before: titleWord, highlight: "Task", font: Theme.Typeface.headline)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                        .accessibilityLabel("Close")
                }
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "\(titleWord)Task", fill: color, action: save)
                    .disabled(!draft.canSave)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.background)
            }
        }
        .tint(color)
        .animation(Motion.quick, value: draft.color)
        .onAppear(perform: load)
        .onChange(of: draft.title) { _, title in
            if !draft.symbolPicked { draft.symbol = TaskSymbols.guess(for: title) }
        }
        .sheet(isPresented: $showsSymbols) {
            SymbolPickerSheet(symbol: draft.symbol, color: color, entitled: model.entitled) { name in
                draft.symbol = name
                draft.symbolPicked = true
            } onLocked: {
                showsSymbols = false
                Task {
                    try? await Task.sleep(for: .milliseconds(450))
                    showsPaywall = true
                }
            }
        }
        .sheet(isPresented: $showsDuration) {
            DurationSheet(duration: $draft.duration)
        }
        .sheet(isPresented: $showsAddAlert) {
            AddAlertSheet { alert in
                if !draft.alerts.contains(alert) { draft.alerts.append(alert) }
            }
        }
        .sheet(isPresented: $showsPaywall) {
            PaywallView(isSheet: true) { showsPaywall = false }
        }
        .sensoryFeedback(.success, trigger: saves)
    }

    private var isNew: Bool {
        if case .new = target { return true }
        return false
    }

    private var titleWord: String {
        switch target {
        case .new: "New "
        case .edit: "Update "
        case .duplicate: "Duplicate "
        }
    }

    private func titleField(color: Color) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button { showsSymbols = true } label: {
                TaskIcon(symbol: draft.symbol, color: color)
            }
            .buttonStyle(PressStyle(scale: 0.92))
            .accessibilityLabel("Choose icon")
            TextField("What?", text: $draft.title, axis: .vertical)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .focused($titleFocused)
                .submitLabel(.done)
                .lineLimit(1...3)
                .onChange(of: draft.title) { _, title in
                    // Return ends editing instead of adding a line break.
                    guard title.contains("\n") else { return }
                    draft.title = title.replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespaces)
                    titleFocused = false
                }
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline))
    }

    private var suggestions: some View {
        let mine = recentSuggestions
        return VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(mine.isEmpty ? "Ideas" : "Recent")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
            FlowLayout(spacing: Theme.Spacing.xs) {
                ForEach(mine.isEmpty ? TaskSuggestion.common : mine) { suggestion in
                    SuggestionChip(suggestion: suggestion) {
                        draft.title = suggestion.title
                        draft.symbol = suggestion.symbol
                        draft.symbolPicked = true
                        draft.duration = suggestion.duration
                    }
                }
            }
        }
        .transition(.opacity)
    }

    private var recentSuggestions: [TaskSuggestion] {
        var seen = Set<String>()
        var result: [TaskSuggestion] = []
        for task in recent where task.anchor == nil && seen.insert(task.title.lowercased()).inserted {
            result.append(TaskSuggestion(title: task.title, symbol: task.symbol, duration: max(task.duration, 1)))
            if result.count == 6 { break }
        }
        return result
    }

    private func alertsSection(color: Color) -> some View {
        EditorSection(title: "Needs alerts?", trailing: model.alertsEnabled ? nil : "Alerts are off in Settings") {
            VStack(spacing: 0) {
                ForEach(TaskAlert.defaults) { alert in
                    AlertRow(alert: alert, isOn: draft.alerts.contains(alert)) { toggle(alert) }
                }
                ForEach(draft.alerts.filter { !TaskAlert.defaults.contains($0) }) { alert in
                    AlertRow(alert: alert, isOn: true) { toggle(alert) }
                }
                Divider().overlay(Theme.hairline)
                Button {
                    if model.entitled { showsAddAlert = true } else { showsPaywall = true }
                } label: {
                    HStack {
                        Label("Add Alert", systemImage: "plus")
                        Spacer()
                        if !model.entitled { Image(systemName: "lock.fill").font(.caption) }
                    }
                    .font(Theme.Typeface.body.weight(.medium))
                    .foregroundStyle(color)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .frame(minHeight: Theme.Size.target)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle(scale: 0.99))
            }
            .card(padding: Theme.Spacing.xxs, radius: Theme.Radius.control)
        }
        .sensoryFeedback(.selection, trigger: draft.alerts)
    }

    private var detailsSection: some View {
        EditorSection(title: "Any details?") {
            VStack(spacing: 0) {
                ForEach($draft.subtasks) { $subtask in
                    SubtaskField(subtask: $subtask) {
                        withAnimation(Motion.quick) { draft.subtasks.removeAll { $0.id == subtask.id } }
                    }
                }
                Button {
                    withAnimation(Motion.quick) { draft.subtasks.append(Subtask(title: "")) }
                } label: {
                    Label("Add Subtask", systemImage: "plus")
                        .font(Theme.Typeface.body.weight(.medium))
                        .foregroundStyle(draft.color.color)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.target, alignment: .leading)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle(scale: 0.99))
                Divider().overlay(Theme.hairline)
                TextField("Add notes, meeting links or phone numbers…", text: $draft.notes, axis: .vertical)
                    .font(Theme.Typeface.body)
                    .lineLimit(3...8)
                    .padding(Theme.Spacing.sm)
            }
            .card(padding: Theme.Spacing.xxs, radius: Theme.Radius.control)
        }
    }

    private func toggle(_ alert: TaskAlert) {
        if let index = draft.alerts.firstIndex(of: alert) {
            draft.alerts.remove(at: index)
        } else {
            draft.alerts.append(alert)
        }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        switch target {
        case .new(let day, let start):
            draft = TaskDraft(day: day, start: start, color: model.themeColor, alerts: model.defaultAlerts)
            titleFocused = true
        case .edit(let task), .duplicate(let task):
            draft = TaskDraft(task: task)
        }
    }

    private func save() {
        guard draft.canSave else { return }
        if !model.entitled && draft.needsPro(defaultAlerts: model.defaultAlerts) {
            showsPaywall = true
            return
        }
        switch target {
        case .new, .duplicate:
            context.insert(draft.makeTask())
        case .edit(let task):
            draft.apply(to: task)
        }
        if !draft.inInbox { model.selectedDay = PlanDay.start(draft.day) }
        TaskActions.save(context)
        saves += 1
        dismiss()
    }
}
