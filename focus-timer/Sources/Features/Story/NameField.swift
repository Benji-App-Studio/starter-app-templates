import SwiftUI

/// "NAME:" and a small field beside it for the pet's name, always in capitals. The label sits on
/// whatever is behind (the sky, a card); only the field itself is boxed, like a form on paper.
struct NameField: View {
    @Binding var text: String
    var focused: FocusState<Bool>.Binding
    /// The label's colour: `onSky` in the story, where it sits on the bare sky; ink on a card.
    var labelTint: Color = Theme.ink

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.field, style: .continuous)
        HStack(spacing: Theme.Spacing.sm) {
            Text(StoryConfig.nameLabel)
                .font(Theme.Typeface.label)
                .tracking(Theme.Typeface.tracking)
                .foregroundStyle(labelTint)
                .accessibilityHidden(true)
            TextField("", text: $text, prompt: Text(StoryConfig.defaultName).foregroundStyle(Theme.inkSoft))
                .font(Theme.Typeface.label)
                .tracking(Theme.Typeface.tracking)
                .foregroundStyle(Theme.ink)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused(focused)
                .accessibilityLabel("Pet name")
                .onChange(of: text) { _, new in
                    // Only trim; rewriting every keystroke drops letters while typing fast.
                    if new.count > StoryConfig.nameLimit { text = String(new.prefix(StoryConfig.nameLimit)) }
                }
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.hit)
                .background(shape.fill(Theme.paper))
                .overlay(shape.strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
                .contentShape(shape)
                .onTapGesture { focused.wrappedValue = true }
        }
        .frame(maxWidth: Theme.Size.nameField)
    }
}
