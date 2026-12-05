import SwiftData
import SwiftUI

/// Profile info: the training passport, a few numbers and the dog's details.
struct ProfileInfo: View {
    let onEdit: () -> Void

    @Environment(AppModel.self) private var model
    @Query private var records: [LessonRecord]
    @Query private var mastered: [MasteredCommand]
    @Query private var walks: [Walk]

    private var progress: TrainingProgress {
        TrainingProgress(records: records, mastered: mastered, pledged: model.passportIssued != nil)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            PassportCard(progress: progress)
            HStack(spacing: Theme.Spacing.sm) {
                StatTile(value: "\(records.count)", label: records.count == 1 ? "Lesson" : "Lessons")
                StatTile(value: "\(mastered.count)", label: "Commands")
                StatTile(value: "\(walks.count)", label: walks.count == 1 ? "Walk" : "Walks")
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack {
                    Text("Details")
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button("Edit", action: onEdit)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(minHeight: Theme.Size.tapTarget)
                }
                VStack(spacing: 0) {
                    detail("Name", model.dog.name)
                    detail("Gender", model.dog.gender == "girl" ? "Girl" : model.dog.gender == "boy" ? "Boy" : "Not set")
                    detail("Breed", model.dog.breed.isEmpty ? "Not set" : model.dog.breed)
                    detail("Age", model.dog.ageText)
                    detail("From a shelter", model.dog.fromShelter ? "Yes" : "No", last: true)
                }
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            }
        }
    }

    private func detail(_ label: String, _ value: String, last: Bool = false) -> some View {
        VStack(spacing: 0) {
            LabeledContent {
                Text(value).foregroundStyle(Theme.ink)
            } label: {
                Text(label).foregroundStyle(Theme.muted)
            }
            .font(Theme.Typeface.body)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.optionHeight - Theme.Spacing.xs)
            if !last {
                Divider().overlay(Theme.hairline).padding(.leading, Theme.Spacing.md)
            }
        }
    }
}
