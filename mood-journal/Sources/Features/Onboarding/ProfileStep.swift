import PhotosUI
import SwiftUI

/// "Create profile": an optional photo and a first name, used to greet the person.
struct ProfileStep: View {
    @Environment(AppModel.self) private var model
    @Environment(ProfileStore.self) private var profile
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
                            .font(.system(.caption, weight: .bold))
                            .foregroundStyle(Theme.onPlum)
                            .frame(width: Theme.Size.avatarBadge, height: Theme.Size.avatarBadge)
                            .background(Theme.plum, in: .circle)
                            .overlay(Circle().stroke(Theme.paper, lineWidth: 3))
                    }
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(profile.photo == nil ? "Add a photo" : "Change photo")
            FilledField(symbol: "person.fill", placeholder: OnboardingConfig.namePlaceholder, text: $name)
                .textContentType(.givenName)
                .submitLabel(.done)
                .focused($nameFocused)
                .onSubmit { if !trimmed.isEmpty { save() } }
        }
        .photosPicker(isPresented: $picksPhoto, selection: $pickedItem, matching: .images)
        .onAppear { name = model.profileName }
        .task {
            // After the page has arrived, so the keyboard does not push it on the way in.
            try? await Task.sleep(for: Motion.beforeKeyboard)
            if name.isEmpty { nameFocused = true }
        }
        .task(id: pickedItem) {
            if let data = await PhotoLoader.load(pickedItem, maxSide: 600) { profile.setPhoto(data) }
        }
    }

    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }

    private func save() {
        model.profileName = trimmed
        nameFocused = false
        next()
    }
}
