import PhotosUI
import SwiftUI

/// Edit profile: photo, name and age range.
struct ProfileEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model
    @Environment(ProfileStore.self) private var profile
    @Environment(ToastCenter.self) private var toasts
    @State private var name = ""
    @State private var age: String?
    @State private var item: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: Theme.Spacing.sm) {
                            AvatarView(photo: profile.photo, name: name)
                            PhotosPicker("Change photo", selection: $item, matching: .images)
                                .font(Theme.Typeface.label)
                            if profile.photo != nil {
                                Button("Remove photo", role: .destructive) { profile.setPhoto(nil) }
                                    .font(Theme.Typeface.caption)
                            }
                        }
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }
                Section("Name") {
                    TextField(OnboardingConfig.namePlaceholder, text: $name)
                        .textContentType(.givenName)
                }
                Section("Age") {
                    Picker("Age", selection: $age) {
                        Text("Not set").tag(String?.none)
                        ForEach(OnboardingConfig.ages, id: \.self) { Text($0).tag(String?.some($0)) }
                    }
                }
            }
            .navigationTitle("Edit profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        model.profileName = name.trimmingCharacters(in: .whitespaces)
                        model.ageRange = age
                        toasts.show("Changes Saved")
                        dismiss()
                    }
                }
            }
            .onAppear {
                name = model.profileName
                age = model.ageRange
            }
            .task(id: item) {
                if let data = await PhotoLoader.load(item, maxSide: 600) { profile.setPhoto(data) }
            }
        }
    }
}
