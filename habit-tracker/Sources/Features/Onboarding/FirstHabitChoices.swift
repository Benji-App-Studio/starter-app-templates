import SwiftUI

/// Habits for the chosen goals in two columns, and a field for an own one.
struct FirstHabitChoices: View {
    @Binding var draft: FirstRunDraft
    var isTyping: FocusState<Bool>.Binding

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: typeSize.isAccessibilitySize ? 1 : 2), spacing: Theme.Spacing.xs) {
                ForEach(draft.choices) { preset in
                    card(isOn: !draft.isOwn && draft.preset == preset) {
                        draft.preset = preset
                        draft.isOwn = false
                        draft.ink = nil
                        isTyping.wrappedValue = false
                    } label: {
                        StampIcon(icon: preset.icon, ink: preset.color)
                        Text(preset.name)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(2)
                            .minimumScaleFactor(0.85)
                            .multilineTextAlignment(.leading)
                    }
                }
            }
            HStack(spacing: Theme.Spacing.xs) {
                StampIcon(icon: "habit-heart", ink: .coral)
                TextField("Or write your own", text: $draft.ownName)
                    .font(Theme.Typeface.bodyStrong)
                    .focused(isTyping)
                    .submitLabel(.done)
                    .frame(minHeight: 54)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .background(Theme.paper, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay { outline(draft.isOwn) }
            .onChange(of: draft.ownName) { _, name in
                draft.isOwn = !name.isEmpty
                if draft.isOwn { draft.ink = nil }
            }
        }
        .animation(Motion.quick, value: draft.preset)
        .sensoryFeedback(.selection, trigger: draft.preset)
    }

    private func card(isOn: Bool, action: @escaping () -> Void, @ViewBuilder label: () -> some View) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                label()
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(Theme.paper, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay { outline(isOn) }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func outline(_ isOn: Bool) -> some View {
        RoundedRectangle(cornerRadius: Theme.Radius.control)
            .strokeBorder(isOn ? Theme.ink : .clear, lineWidth: Theme.Line.selection)
    }
}
