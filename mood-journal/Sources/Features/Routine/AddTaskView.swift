import SwiftUI

/// "Add New Task": write your own, or add one of the popular picks. Either opens the task sheet.
struct AddTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var custom = ""
    @State private var mode: TaskEditorMode?
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.sm) {
                    newTaskCard
                    ForEach(RoutineConfig.picks) { pick in
                        Button { mode = .pick(pick) } label: { pickRow(pick) }
                            .buttonStyle(PressStyle())
                            .accessibilityHint("Opens the task settings")
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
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

    /// Your own task: a warm card with a flag tile, the field, and a round plus.
    private var newTaskCard: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "flag.fill")
                .font(.system(.callout, weight: .semibold))
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .foregroundStyle(Theme.flame)
                .frame(width: Theme.Size.taskIcon, height: Theme.Size.taskIcon)
                .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.small - 3))
            VStack(alignment: .leading, spacing: 2) {
                Text("New Task")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.Tint.sunInk)
                TextField("Add what's on your mind", text: $custom)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .focused($focused)
                    .submitLabel(.next)
                    .onSubmit(addCustom)
            }
            Button(action: addCustom) {
                Image(systemName: "plus")
                    .font(.system(.callout, weight: .bold))
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    .foregroundStyle(Theme.flame)
                    .frame(width: Theme.Size.smallIcon, height: Theme.Size.smallIcon)
                    .background(Theme.card, in: .circle)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
                    .opacity(trimmed.isEmpty ? Theme.Opacity.disabled : 1)
            }
            .buttonStyle(PressStyle())
            .disabled(trimmed.isEmpty)
            .accessibilityLabel("Add your task")
        }
        .padding(.leading, Theme.Spacing.sm)
        .padding(.trailing, Theme.Spacing.xxs)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.taskRow)
        .background(Theme.Tint.sun, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.control).strokeBorder(Theme.flame.opacity(0.6), lineWidth: 1.5))
    }

    private func pickRow(_ pick: PopularPick) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: pick.symbol)
                .font(.system(.callout, weight: .semibold))
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .foregroundStyle(pick.action.tint.ink)
                .frame(width: Theme.Size.taskIcon, height: Theme.Size.taskIcon)
                .background(pick.action.tint.fill, in: .rect(cornerRadius: Theme.Radius.small - 3))
            VStack(alignment: .leading, spacing: 2) {
                Text("\(pick.category):")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Text(pick.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
            }
            Spacer(minLength: Theme.Spacing.xs)
            Image(systemName: "plus")
                .font(.system(.footnote, weight: .bold))
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.smallIcon, height: Theme.Size.smallIcon)
                .background(Theme.accent.opacity(0.12), in: .circle)
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.taskRow)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
        .contentShape(.rect)
    }

    private var trimmed: String { custom.trimmingCharacters(in: .whitespaces) }

    private func addCustom() {
        guard !trimmed.isEmpty else { return }
        focused = false
        mode = .custom(trimmed)
    }
}
