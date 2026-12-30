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
    /// The photo shown here. It is kept only with Save, as the name and the age are.
    @State private var photo: Data?
    @State private var item: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section {
                        HStack {
                            Spacer()
                            VStack(spacing: Theme.Spacing.sm) {
                                AvatarView(photo: photo, name: name)
                                PhotosPicker("Change photo", selection: $item, matching: .images)
                                    .font(Theme.Typeface.label)
                                if photo != nil {
                                    Button("Remove photo", role: .destructive) {
                                        photo = nil
                                        item = nil
                                    }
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
                .listRowBackground(Theme.card)
            }
            .scrollContentBackground(.hidden)
            .paperBackground()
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
                        if photo != profile.photo { profile.setPhoto(photo) }
                        toasts.show("Changes Saved")
                        dismiss()
                    }
                }
            }
            .onAppear {
                name = model.profileName
                age = model.ageRange
                photo = profile.photo
            }
            .task(id: item) {
                if let data = await PhotoLoader.load(item, maxSide: 600) { photo = data }
            }
        }
    }
}
