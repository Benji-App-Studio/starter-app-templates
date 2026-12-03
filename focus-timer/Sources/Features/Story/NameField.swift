import SwiftUI

/// "NAME:" and a cream field for the pet's name, always in capitals.
struct NameField: View {
    @Binding var text: String
    var focused: FocusState<Bool>.Binding

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(StoryConfig.nameLabel)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            TextField("", text: $text, prompt: Text(StoryConfig.defaultName).foregroundStyle(Theme.inkSoft))
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused(focused)
                .accessibilityLabel("Pet name")
                .onChange(of: text) { _, new in
                    let capped = String(new.uppercased().prefix(StoryConfig.nameLimit))
                    if capped != new { text = capped }
                }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.field)
        .background(RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous).fill(Theme.cream))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous).strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
        .frame(maxWidth: Theme.Size.cardMaxWidth)
    }
}
