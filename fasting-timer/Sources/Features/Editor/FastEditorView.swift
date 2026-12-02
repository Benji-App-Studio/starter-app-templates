import SwiftData
import SwiftUI

/// The sheet for logging a past fast, fixing a saved one, or moving the start of the running one.
/// It edits a draft; nothing is written until Save.
struct FastEditorView: View {
    let target: EditorTarget
    private let preferences: FastingPreferences

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var protocolID: String
    @State private var startedAt: Date
    @State private var endedAt: Date
    @State private var confirmsDelete = false
    @State private var saves = 0
    private let isRunning: Bool

    init(target: EditorTarget, preferences: FastingPreferences) {
        self.target = target
        self.preferences = preferences
        let draft = target.fast.map(FastDraft.init(fast:)) ?? FastDraft(newFrom: preferences)
        isRunning = target.fast?.isRunning ?? false
        _protocolID = State(initialValue: draft.protocolID)
        _startedAt = State(initialValue: draft.startedAt)
        _endedAt = State(initialValue: draft.endedAt ?? .now)
    }

    private var draft: FastDraft {
        FastDraft(protocolID: protocolID, startedAt: startedAt, endedAt: isRunning ? nil : endedAt)
    }

    private var title: String {
        switch target {
        case .new: "Log a past fast"
        case .edit: isRunning ? "Edit start time" : "Edit fast"
        }
    }

    var body: some View {
        NavigationStack {
            TimelineView(.everyMinute) { timeline in
                Form {
                    Section("Plan") {
                        ProtocolPicker(selection: protocolID, inset: 0, onSelect: selectPlan)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }

                    Section {
                        DatePicker("Started", selection: $startedAt, in: ...timeline.date)
                        if !isRunning {
                            DatePicker("Ended", selection: $endedAt, in: ...timeline.date)
                        }
                    } footer: {
                        if let problem = draft.problem(at: timeline.date) {
                            Text(problem)
                                .foregroundStyle(Theme.danger)
                        }
                    }
                    .listRowBackground(Theme.surface)

                    Section {
                        DraftSummary(draft: draft, isRunning: isRunning, now: timeline.date)
                    }
                    .listRowBackground(Theme.surface)

                    if target.fast != nil {
                        Section {
                            Button(isRunning ? "Discard fast" : "Delete fast", systemImage: "trash", role: .destructive) {
                                confirmsDelete = true
                            }
                            .confirmationDialog(
                                isRunning ? "Discard this fast?" : "Delete this fast?",
                                isPresented: $confirmsDelete,
                                titleVisibility: .visible
                            ) {
                                Button(isRunning ? "Discard" : "Delete", role: .destructive, action: delete)
                            } message: {
                                Text(isRunning ? "The timer stops and nothing is saved." : "It leaves your history and streak.")
                            }
                        }
                        .listRowBackground(Theme.surface)
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel", systemImage: "xmark", role: .cancel) { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save", systemImage: "checkmark", role: .confirm, action: save)
                            .disabled(draft.problem(at: timeline.date) != nil)
                    }
                }
            }
            .textCase(nil)
            .scrollContentBackground(.hidden)
            .background(NightSky())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        }
        .sensoryFeedback(.success, trigger: saves)
        .presentationDetents([.large])
    }

    private func selectPlan(_ plan: FastingProtocol) {
        protocolID = plan.id
    }

    private func save() {
        guard draft.problem(at: .now) == nil else { return }
        let draft = draft
        saves += 1
        Task {
            await FastActions.save(draft, into: target.fast, context: context, preferences: preferences)
            dismiss()
        }
    }

    private func delete() {
        guard let fast = target.fast else { return }
        FastActions.delete(fast, context: context)
        dismiss()
    }
}
