import SwiftData
import SwiftUI

/// Every fast, newest first. Tap to edit; swipe or the editor to delete (with a confirm), then
/// Undo for a few seconds.
struct HistoryView: View {
    @Environment(FastingPreferences.self) private var preferences
    @Environment(\.modelContext) private var context
    @Query(sort: \Fast.startedAt, order: .reverse) private var fasts: [Fast]
    @State private var editor: EditorTarget?
    @State private var pendingDelete: Fast?
    @State private var deleted: DeletedFast?
    @State private var confirmsDelete = false

    var body: some View {
        List {
            if fasts.isEmpty {
                ContentUnavailableView {
                    Label("No fasts yet", systemImage: "timer")
                } description: {
                    Text("Start a fast on the Fast tab, or log one you did earlier.")
                } actions: {
                    Button("Log a past fast") { editor = .new }
                }
                .listRowBackground(Color.clear)
            }
            ForEach(fasts) { fast in
                Button { editor = .edit(fast) } label: {
                    HistoryRow(fast: fast)
                }
                .buttonStyle(PressStyle())
                .listRowBackground(Theme.surface)
                .swipeActions {
                    Button("Delete", systemImage: "trash", role: .destructive) {
                        pendingDelete = fast
                        confirmsDelete = true
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add fast", systemImage: "plus") { editor = .new }
            }
        }
        .confirmationDialog("Delete this fast?", isPresented: $confirmsDelete, titleVisibility: .visible, presenting: pendingDelete) { fast in
            Button("Delete", role: .destructive) { delete(fast) }
        } message: { _ in
            Text("It leaves your history and streak.")
        }
        .sheet(item: $editor) { target in
            FastEditorView(target: target, preferences: preferences) { copy in show(copy) }
        }
        .safeAreaInset(edge: .bottom) {
            if let deleted {
                HStack {
                    Text("Fast deleted").foregroundStyle(Theme.ink)
                    Spacer()
                    LinkButton(title: "Undo", color: Theme.accent) {
                        Task { await FastActions.restore(deleted, context: context, preferences: preferences) }
                        self.deleted = nil
                    }
                }
                .font(Theme.Typeface.callout)
                .padding(.horizontal, Theme.Spacing.md)
                .background(Theme.surface, in: .capsule)
                .padding(Theme.Spacing.gutter)
                .transition(.opacity)
            }
        }
        .animation(Motion.quick, value: deleted == nil)
    }

    private func delete(_ fast: Fast) {
        if let copy = FastActions.delete(fast, context: context) { show(copy) }
    }

    private func show(_ copy: DeletedFast) {
        deleted = copy
        Task {
            try? await Task.sleep(for: .seconds(5))
            if deleted == copy { deleted = nil }
        }
    }
}
