import SwiftUI

/// "Add New Task": write your own, or add one of the popular picks. Either opens the task sheet.
struct AddTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var custom = ""
    @State private var mode: TaskEditorMode?
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: Theme.Spacing.sm) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("New Task")
                                .font(Theme.Typeface.captionBold)
                                .foregroundStyle(Theme.secondary)
                            TextField("Add what's on your mind", text: $custom)
                                .font(Theme.Typeface.body)
                                .focused($focused)
                                .submitLabel(.next)
                                .onSubmit(addCustom)
                        }
                        Button(action: addCustom) {
                            Image(systemName: "plus")
                                .font(.system(.body, weight: .bold))
                                .foregroundStyle(Theme.onAccent)
                                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                                .background(Theme.accent, in: .circle)
                                .opacity(trimmed.isEmpty ? Theme.Opacity.disabled : 1)
                        }
                        .buttonStyle(PressStyle())
                        .disabled(trimmed.isEmpty)
                        .accessibilityLabel("Add your task")
                    }
                }
                Section("Popular picks") {
                    ForEach(RoutineConfig.picks) { pick in
                        Button { mode = .pick(pick) } label: {
                            HStack(spacing: Theme.Spacing.sm) {
                                Image(systemName: pick.symbol)
                                    .foregroundStyle(Theme.accent)
                                    .frame(width: Theme.Size.smallIcon)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(pick.category)
                                        .font(Theme.Typeface.caption)
                                        .foregroundStyle(Theme.secondary)
                                    Text(pick.title)
                                        .font(Theme.Typeface.headline)
                                        .foregroundStyle(Theme.ink)
                                }
                                Spacer()
                                Image(systemName: "plus.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(Theme.accent)
                            }
                            .frame(minHeight: Theme.Size.tapTarget)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Opens the task settings")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .paperBackground()
            .navigationTitle("Add New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .sheet(item: $mode) { mode in
                TaskEditorView(mode: mode) { dismiss() }
                    .toastHost()
            }
        }
    }

    private var trimmed: String { custom.trimmingCharacters(in: .whitespaces) }

    private func addCustom() {
        guard !trimmed.isEmpty else { return }
        focused = false
        mode = .custom(trimmed)
    }
}
