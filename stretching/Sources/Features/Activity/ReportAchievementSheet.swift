import PhotosUI
import SwiftData
import SwiftUI

/// Report a milestone only you can see: choose it, pick the date, add a photo if you like, Submit.
struct ReportAchievementSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var kind: AchievementKind?
    @State private var date = Date.now
    @State private var photoItem: PhotosPickerItem?
    @State private var photoData: Data?

    var body: some View {
        NavigationStack {
            Form {
                Section("Achievement") {
                    ForEach(AchievementKind.reportable) { option in
                        Button { kind = option } label: {
                            HStack {
                                Label(option.title, systemImage: option.symbol)
                                    .foregroundStyle(Theme.ink)
                                Spacer()
                                if kind == option {
                                    Image(systemName: "checkmark")
                                        .font(.body.weight(.semibold))
                                        .foregroundStyle(Theme.accent)
                                }
                            }
                            .contentShape(.rect)
                        }
                        .accessibilityAddTraits(kind == option ? .isSelected : [])
                    }
                }
                Section("When") {
                    DatePicker("Date", selection: $date, in: ...Date.now, displayedComponents: .date)
                }
                Section {
                    let pickerTitle = photoData == nil ? "Add a photo" : "Change photo"
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label(pickerTitle, systemImage: "photo")
                    }
                    if let photoData {
                        PhotoThumb(data: photoData)
                            .frame(height: 180)
                            .frame(maxWidth: .infinity)
                            .clipShape(.rect(cornerRadius: Theme.Radius.control))
                    }
                } header: {
                    Text("Photo")
                } footer: {
                    Text("Optional. Stored on this iPhone only.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Report an achievement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Submit") { submit() }.disabled(kind == nil)
                }
            }
            .sensoryFeedback(.selection, trigger: kind)
            .onChange(of: photoItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self) {
                        photoData = PhotoThumb.compressed(data)
                    }
                }
            }
        }
    }

    private func submit() {
        guard let kind else { return }
        context.insert(ReportedAchievement(kind: kind, date: date, photoData: photoData))
        try? context.save()
        model.showToast("\(kind.title) added")
        dismiss()
    }
}
