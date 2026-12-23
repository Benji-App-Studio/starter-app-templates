import SwiftUI

/// "Create a task": the first task's title field as a floating card, with its guessed icon in a
/// circle on the left and a check on the right that fills once there is a title.
struct TaskEntryCard: View {
    @Binding var draft: TaskDraft
    let onSubmit: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: draft.trimmedTitle.isEmpty ? "pencil.and.scribble" : draft.symbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(draft.trimmedTitle.isEmpty ? AnyShapeStyle(.tint.opacity(0.7)) : AnyShapeStyle(Theme.onAccent))
                .frame(width: 48, height: 48)
                .background(draft.trimmedTitle.isEmpty ? AnyShapeStyle(Theme.sunk) : AnyShapeStyle(.tint), in: .circle)
                .contentTransition(.symbolEffect(.replace))
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                TextField("Create a task", text: $draft.title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                    .focused($focused)
                    .submitLabel(.continue)
                    .onSubmit(onSubmit)
                Rectangle()
                    .fill(focused ? AnyShapeStyle(.tint) : AnyShapeStyle(Theme.muted.opacity(0.4)))
                    .frame(height: focused ? 2 : 1)
            }
            Image(systemName: draft.canSave ? "checkmark.circle.fill" : "checkmark.circle")
                .font(.title2)
                .foregroundStyle(draft.canSave ? AnyShapeStyle(.tint) : AnyShapeStyle(Theme.muted.opacity(0.5)))
                .contentTransition(.symbolEffect(.replace))
                .accessibilityHidden(true)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .shadow(color: .black.opacity(0.07), radius: 14, y: 6)
        .animation(Motion.quick, value: draft.canSave)
        .animation(Motion.quick, value: focused)
    }
}
