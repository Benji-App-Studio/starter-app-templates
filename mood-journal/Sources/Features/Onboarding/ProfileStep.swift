import PhotosUI
import SwiftUI

/// "Create profile": an optional photo and a first name, used to greet the person.
struct ProfileStep: View {
    @Environment(AppModel.self) private var model
    @Environment(ProfileStore.self) private var profile
    @Environment(ToastCenter.self) private var toasts
    @State private var name = ""
    @State private var pickedItem: PhotosPickerItem?
    @State private var picksPhoto = false
    @FocusState private var nameFocused: Bool
    let next: () -> Void

    var body: some View {
        OnboardingPage(button: OnboardingConfig.profileButton, isEnabled: !trimmed.isEmpty, action: save) {
            OnboardingTitle(title: OnboardingConfig.profileTitle)
            Button { picksPhoto = true } label: {
                AvatarView(photo: profile.photo, name: trimmed)
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "plus")
                            .font(.system(.callout, weight: .bold))
                            .foregroundStyle(Theme.onAccent)
                            .frame(width: Theme.Size.smallIcon, height: Theme.Size.smallIcon)
                            .background(Theme.accent, in: .circle)
                            .overlay(Circle().stroke(Theme.paper, lineWidth: 3))
                    }
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(profile.photo == nil ? "Add a photo" : "Change photo")
            TextField(OnboardingConfig.namePlaceholder, text: $name)
                .font(Theme.Typeface.body)
                .textContentType(.givenName)
                .submitLabel(.done)
                .focused($nameFocused)
                .padding(Theme.Spacing.md)
                .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
                .overlay(RoundedRectangle(cornerRadius: Theme.Radius.control).stroke(nameFocused ? Theme.accent : Theme.hairline))
                .onSubmit { if !trimmed.isEmpty { save() } }
        }
        .photosPicker(isPresented: $picksPhoto, selection: $pickedItem, matching: .images)
        .onAppear { name = model.profileName }
        .task(id: pickedItem) {
            if let data = await PhotoLoader.load(pickedItem, maxSide: 600) { profile.setPhoto(data) }
        }
    }

    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }

    private func save() {
        model.profileName = trimmed
        nameFocused = false
        toasts.show(OnboardingConfig.profileCreated)
        next()
    }
}
