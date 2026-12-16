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
            StatRow {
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
            }
        }
    }

    /// One detail as the reference shows it: a small caps label over the value, on a hairline.
    private func detail(_ label: String, _ value: String, last: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(label)
                .font(Theme.Typeface.small.weight(.semibold))
                .textCase(.uppercase)
                .foregroundStyle(Theme.muted)
            Text(value)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, Theme.Spacing.sm)
                .overlay(alignment: .bottom) {
                    if !last {
                        Rectangle().fill(Theme.outline).frame(height: 1)
                    }
                }
        }
        .padding(.top, Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
