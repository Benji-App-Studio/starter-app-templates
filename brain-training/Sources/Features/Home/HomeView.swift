import SwiftData
import SwiftUI

/// Placeholder core feature: a list of notes stored with SwiftData. A niche replaces this folder.
struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Entry.createdAt, order: .reverse) private var entries: [Entry]
    @State private var isAdding = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(entries) { entry in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(entry.text)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(2)
                        Text(entry.createdAt, format: .dateTime.day().month().hour().minute())
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    .padding(.vertical, Theme.Spacing.xxs)
                }
                .onDelete { offsets in
                    offsets.map { entries[$0] }.forEach(context.delete)
                }
            }
            .overlay {
                if entries.isEmpty {
                    ContentUnavailableView {
                        Label("No entries yet", systemImage: "square.and.pencil")
                    } description: {
                        Text("Add your first one and it stays on this phone.")
                    } actions: {
                        Button("Add entry") { isAdding = true }
                            .buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle("Home")
            .toolbar {
                Button("Add entry", systemImage: "plus") { isAdding = true }
            }
            .sheet(isPresented: $isAdding) {
                AddEntrySheet()
            }
        }
    }
}

private struct AddEntrySheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            Form {
                TextField("What happened?", text: $text, axis: .vertical)
                    .focused($focused)
            }
            .navigationTitle("New entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        context.insert(Entry(text: text.trimmingCharacters(in: .whitespacesAndNewlines)))
                        dismiss()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear { focused = true }
        }
        .presentationDetents([.medium])
    }
}
