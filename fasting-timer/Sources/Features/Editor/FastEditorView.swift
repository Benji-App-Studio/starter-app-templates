import SwiftData
import SwiftUI

/// The sheet for logging a past fast, fixing a saved one, or moving the start of the running one.
/// It edits a draft; nothing is written until Save. A time that does not make sense is explained
/// right under its picker, and Save waits until it is fixed.
struct FastEditorView: View {
    let target: EditorTarget
    private let preferences: FastingPreferences
    /// Called with a copy of the fast after Delete, so the screen underneath can offer Undo.
    private let onDeleted: ((DeletedFast) -> Void)?

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var protocolID: String
    @State private var startedAt: Date
    @State private var endedAt: Date
    @State private var confirmsDelete = false
    @State private var storeProblem: String?
    @State private var isSaving = false
    @State private var saves = 0
    private let isRunning: Bool

    init(target: EditorTarget, preferences: FastingPreferences, onDeleted: ((DeletedFast) -> Void)? = nil) {
        self.target = target
        self.preferences = preferences
        self.onDeleted = onDeleted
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
                        DatePicker("Started", selection: $startedAt)
                        if let problem = draft.startProblem(at: timeline.date) {
                            FieldProblem(text: problem)
                                .listRowSeparator(.hidden, edges: .top)
                        }
                        if !isRunning {
                            DatePicker("Ended", selection: $endedAt)
                            if let problem = draft.endProblem(at: timeline.date) {
                                FieldProblem(text: problem)
                                    .listRowSeparator(.hidden, edges: .top)
                            }
                        }
                    }
                    .listRowBackground(Theme.surface)
                    .animation(Motion.quick, value: draft.problem(at: timeline.date))

                    Section {
                        DraftSummary(draft: draft, isRunning: isRunning, now: timeline.date)
                    } footer: {
                        if let storeProblem {
                            FieldProblem(text: storeProblem)
                        }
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
                            .disabled(draft.problem(at: timeline.date) != nil || isSaving)
                    }
                }
            }
            .textCase(nil)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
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
        storeProblem = nil
        isSaving = true
        Task {
            let saved = await FastActions.save(draft, into: target.fast, context: context, preferences: preferences)
            isSaving = false
            if saved {
                saves += 1
                dismiss()
            } else {
                storeProblem = "The fast could not be saved. Try Save again; if it keeps failing, close and reopen the app."
            }
        }
    }

    private func delete() {
        guard let fast = target.fast else { return }
        guard let copy = FastActions.delete(fast, context: context) else {
            storeProblem = "The fast could not be deleted. Try again; if it keeps failing, close and reopen the app."
            return
        }
        onDeleted?(copy)
        dismiss()
    }
}
