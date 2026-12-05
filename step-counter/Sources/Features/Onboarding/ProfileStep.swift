import SwiftUI

struct ProfileStep: View {
    @Environment(Profile.self) private var profile
    @FocusState private var nameFocused: Bool

    var body: some View {
        @Bindable var profile = profile
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                StepTitle(title: "Create your profile", detail: "Just a name and a color. No account, no email.")
                AvatarView(initial: profile.name.isEmpty ? "?" : profile.initial, tint: profile.tint.color, size: Theme.Size.avatarLarge)
                    .animation(Motion.quick, value: profile.tint)
                TextField("Your name", text: $profile.name)
                    .font(Theme.Typeface.title3)
                    .textContentType(.givenName)
                    .submitLabel(.done)
                    .focused($nameFocused)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.primaryButton)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.control)
                            .strokeBorder(nameFocused ? Theme.accent : Theme.hairline, lineWidth: nameFocused ? 2 : 1)
                    }
                TintPicker(selection: $profile.tint)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}
