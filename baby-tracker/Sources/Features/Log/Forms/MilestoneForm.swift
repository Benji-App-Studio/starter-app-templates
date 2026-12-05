import SwiftUI

/// The date a milestone was reached, and a note.
struct MilestoneForm: View {
    @Bindable var draft: LogDraft
    let birthDate: Date?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            Text(MilestonesConfig.all.first { $0.id == draft.title }?.text ?? "Milestone")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            FormGroup {
                DateRow(label: "Date", date: $draft.start, components: .date)
                if let birthDate {
                    FormRow(label: "Age") {
                        Text(Format.ageShort(birth: birthDate, at: draft.start)).foregroundStyle(Theme.secondary)
                    }
                }
            }
            Text(MilestonesConfig.source)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
    }
}
