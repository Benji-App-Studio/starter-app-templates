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
    @State private var isLoadingPhoto = false
    @State private var notice: Notice?

    var body: some View {
        NavigationStack {
            Form {
                Group {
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
                            PhotoThumb(data: photoData, side: 900)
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
                .listRowBackground(Theme.surface)
            }
            .scrollContentBackground(.hidden)
            .presentationBackground(Theme.background)
            .background(Theme.background)
            .navigationTitle("New milestone")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { submit() }.disabled(kind == nil || isLoadingPhoto)
                }
            }
            .sensoryFeedback(.selection, trigger: kind)
            .noticeAlert($notice)
            // Starts again for each choice, so a slow first photo cannot replace the second one.
            .task(id: photoItem) {
                guard let photoItem else { return }
                isLoadingPhoto = true
                let data = await PhotoFile.load(photoItem)
                guard !Task.isCancelled else { return }
                isLoadingPhoto = false
                if let data { photoData = data } else { notice = PhotoFile.unreadable }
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
