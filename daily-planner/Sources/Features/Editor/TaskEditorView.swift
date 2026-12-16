import SwiftData
import SwiftUI

/// New Task / Edit Task / Duplicate Task: what, when, how long, color, how often, alerts and
/// details, with the save button in the task's color. The layout follows the reference sheet:
/// grey section labels, segmented tracks, and soft tinted rows instead of boxed cards.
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
    @State private var showsDay = false
    @State private var showsPaywall = false
    @State private var saves = 0
    @FocusState private var titleFocused: Bool

    var body: some View {
        let color = draft.color.color
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                titleField(color: color)
                if draft.title.isEmpty && isNew {
                    suggestions
                } else {
                    whenSection(color: color)
                    EditorSection(title: "How long?") {
                        DurationChips(duration: $draft.duration, color: color)
                    } trailing: {
                        SectionLink(title: "More…") { showsDuration = true }
                    }
                    EditorSection(title: "What color?") {
                        ColorDots(selection: $draft.color)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(Theme.sunk.opacity(0.7), in: .rect(cornerRadius: Theme.Radius.control))
                    } trailing: {
                        SectionLink(title: "Icon…") { showsSymbols = true }
                    }
                    if !draft.inInbox {
                        EditorSection(title: "How often?") {
                            RepeatPicker(selection: $draft.repeatRule, color: color, locked: !model.entitled) {
                                showsPaywall = true
                            }
                        }
                        alertsSection(color: color)
                    }
                    detailsSection(color: color)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.md)
            .animation(Motion.step, value: draft.title.isEmpty)
        }
        .scrollDismissesKeyboard(.immediately)
        .background(Theme.surface)
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "\(titleWord)Task", fill: color, action: save)
                .disabled(!draft.canSave)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.surface)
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
        .sheet(isPresented: $showsDay) {
            DayPickerSheet(day: $draft.day, color: color)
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

    /// "New Task" on the left with "Task" in the task color, the close X on the right, and a
    /// hairline under it, like the reference's sheet header.
    private var header: some View {
        HStack {
            HighlightTitle(before: titleWord, highlight: "Task", font: Theme.Typeface.title)
            Spacer()
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(Theme.secondary)
                    .frame(width: Theme.Size.target, height: Theme.Size.target)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Close")
        }
        .padding(.leading, Theme.Spacing.gutter)
        .padding(.trailing, Theme.Spacing.sm)
        .padding(.top, Theme.Spacing.lg)
        .padding(.bottom, Theme.Spacing.xs)
        .background(Theme.surface)
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
    }

    @ViewBuilder
    private func whenSection(color: Color) -> some View {
        if draft.inInbox {
            EditorSection(title: "When?") {
                Label("In the Inbox", systemImage: "tray.fill")
                    .font(Theme.Typeface.body.weight(.medium))
                    .foregroundStyle(color)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                    .background(Theme.sunk.opacity(0.7), in: .rect(cornerRadius: Theme.Radius.control))
            } trailing: {
                SectionLink(title: "Add Time") {
                    withAnimation(Motion.step) { draft.inInbox = false }
                }
            }
        } else {
            EditorSection(title: "When?") {
                VStack(spacing: Theme.Spacing.xs) {
                    TimeWheel(minute: $draft.startMinute, duration: draft.duration, color: color, width: 210)
                    Button { showsDay = true } label: {
                        Label(TimeText.shortDate(draft.day), systemImage: "calendar")
                            .font(Theme.Typeface.callout.weight(.medium))
                            .foregroundStyle(color)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .frame(minHeight: Theme.Size.target)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("Day, \(draft.day.formatted(date: .complete, time: .omitted))")
                    .accessibilityHint("Opens the calendar")
                }
            } trailing: {
                Menu {
                    Button("Pick a Day", systemImage: "calendar") { showsDay = true }
                    Button("Move to Inbox", systemImage: "tray") {
                        withAnimation(Motion.step) { draft.inInbox = true }
                    }
                } label: {
                    Text("More…")
                        .foregroundStyle(color)
                        .frame(minHeight: Theme.Size.target)
                        .contentShape(.rect)
                }
            }
        }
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

    /// The icon on a white tile, and the title on an underline: no box around the text.
    private func titleField(color: Color) -> some View {
        HStack(alignment: .center, spacing: Theme.Spacing.md) {
            Button { showsSymbols = true } label: {
                Image(systemName: draft.symbol)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(width: 48, height: 48)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(PressStyle(scale: 0.92))
            .accessibilityLabel("Choose icon")
            VStack(spacing: Theme.Spacing.xs) {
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
                Rectangle()
                    .fill(titleFocused ? AnyShapeStyle(color) : AnyShapeStyle(Theme.muted.opacity(0.5)))
                    .frame(height: titleFocused ? 2 : 1)
                    .animation(Motion.quick, value: titleFocused)
            }
        }
    }

    private var suggestions: some View {
        let mine = recentSuggestions
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(mine.isEmpty ? "Here are some suggestions:" : "Recently planned:")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
            ForEach(mine.isEmpty ? TaskSuggestion.common : mine) { suggestion in
                SuggestionRow(suggestion: suggestion) {
                    draft.title = suggestion.title
                    draft.symbol = suggestion.symbol
                    draft.symbolPicked = true
                    draft.duration = suggestion.duration
                    if mine.contains(suggestion) { draft.color = suggestion.color }
                }
            }
        }
        .transition(.opacity)
    }

    private var recentSuggestions: [TaskSuggestion] {
        var seen = Set<String>()
        var result: [TaskSuggestion] = []
        for task in recent where task.anchor == nil && seen.insert(task.title.lowercased()).inserted {
            result.append(TaskSuggestion(title: task.title, symbol: task.symbol, duration: max(task.duration, 1),
                                         color: task.color))
            if result.count == 6 { break }
        }
        return result
    }

    private func alertsSection(color: Color) -> some View {
        EditorSection(title: "Needs alerts?") {
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(TaskAlert.defaults) { alert in
                    AlertRow(alert: alert, isOn: draft.alerts.contains(alert)) { toggle(alert) }
                }
                ForEach(draft.alerts.filter { !TaskAlert.defaults.contains($0) }) { alert in
                    AlertRow(alert: alert, isOn: true) { toggle(alert) }
                }
                Button {
                    if model.entitled { showsAddAlert = true } else { showsPaywall = true }
                } label: {
                    HStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: model.entitled ? "plus.circle.fill" : "lock.fill")
                        Text("Add Alert")
                    }
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(color)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
                    .background(Theme.sunk.opacity(0.7), in: .rect(cornerRadius: Theme.Radius.control))
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle(scale: 0.98))
            }
        } trailing: {
            if !model.alertsEnabled {
                Label("Off", systemImage: "bell.slash.fill")
                    .foregroundStyle(Theme.muted)
                    .accessibilityLabel("Alerts are off in Settings")
            }
        }
        .sensoryFeedback(.selection, trigger: draft.alerts)
    }

    /// "Add Subtask" is a bar in the task color on top of the notes field, like the reference.
    private func detailsSection(color: Color) -> some View {
        EditorSection(title: "Any details?") {
            VStack(spacing: 0) {
                Button {
                    withAnimation(Motion.quick) { draft.subtasks.append(Subtask(title: "")) }
                } label: {
                    Label("Add Subtask", systemImage: "plus.circle")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.target, alignment: .leading)
                        .background(color)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle(scale: 0.99))
                ForEach($draft.subtasks) { $subtask in
                    SubtaskField(subtask: $subtask) {
                        withAnimation(Motion.quick) { draft.subtasks.removeAll { $0.id == subtask.id } }
                    }
                    .transition(.opacity)
                }
                TextField("Add notes, meeting links or phone numbers…", text: $draft.notes, axis: .vertical)
                    .font(Theme.Typeface.body)
                    .lineLimit(4...8)
                    .padding(Theme.Spacing.md)
            }
            .background(Theme.sunk.opacity(0.7))
            .clipShape(.rect(cornerRadius: Theme.Radius.control))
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
