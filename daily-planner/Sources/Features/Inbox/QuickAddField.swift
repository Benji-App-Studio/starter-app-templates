import SwiftUI

/// Type a to-do and press return; it lands in the inbox with no time yet.
struct QuickAddField: View {
    let onAdd: (String) -> Void
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "plus.circle.fill")
                .font(.title2)
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
            TextField("Add a to-do…", text: $text)
                .font(Theme.Typeface.body)
                .focused($focused)
                .submitLabel(.done)
                .onSubmit(add)
            if !text.isEmpty {
                Button(action: add) {
                    Text("Add")
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .frame(minWidth: Theme.Size.target, minHeight: Theme.Size.target)
                        .contentShape(.rect)
                }
                .transition(.opacity)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: 52)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.control).strokeBorder(Theme.hairline))
        .animation(Motion.quick, value: text.isEmpty)
    }

    private func add() {
        let title = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        onAdd(title)
        text = ""
        focused = true
    }
}
