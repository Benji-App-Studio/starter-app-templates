import SwiftData
import SwiftUI

/// Profile info: the training passport, the numbers so far and the dog's details.
struct ProfileInfo: View {
    let onEdit: () -> Void

    @Environment(AppModel.self) private var model
    @Query private var records: [LessonRecord]
    @Query private var mastered: [MasteredCommand]
    @Query private var walks: [Walk]
    @Query private var sessions: [TrainingSession]

    private var progress: TrainingProgress {
        TrainingProgress(records: records, mastered: mastered, pledged: model.passportIssued != nil)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            PassportCard(progress: progress)
            VStack(spacing: Theme.Spacing.sm) {
                StatRow {
                    StatTile(value: "\(progress.lessons.count)", label: progress.lessons.count == 1 ? "Lesson done" : "Lessons done")
                    StatTile(value: "\(progress.commands.count)", label: progress.commands.count == 1 ? "Command known" : "Commands known")
                }
                StatRow {
                    StatTile(value: WalkFormat.duration(sessions.reduce(0) { $0 + $1.seconds }), label: "Practised")
                    StatTile(value: "\(walks.count)", label: walks.count == 1 ? "Walk" : "Walks")
                }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack {
                    Text("Details")
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button("Edit", action: onEdit)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                RowCard {
                    ValueLine(title: "Gender") { Text(model.dog.gender == "girl" ? "Girl" : "Boy") }
                    ValueLine(title: "Breed") { Text(model.dog.breed) }
                    ValueLine(title: "Age") { Text(model.dog.ageText) }
                    ValueLine(title: "From a shelter") { Text(model.dog.fromShelter ? "Yes" : "No") }
                }
            }
        }
    }
}
