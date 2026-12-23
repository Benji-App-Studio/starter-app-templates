import SwiftUI

/// The milestone in serif, the date it was reached and the baby's age then.
struct MilestoneForm: View {
    @Bindable var draft: LogDraft
    let birthDate: Date?

    var body: some View {
        FormGroup {
            VStack(spacing: Theme.Spacing.xs) {
                Text(MilestonesConfig.all.first { $0.id == draft.title }?.text ?? "Milestone")
                    .font(.system(.title3, design: .serif))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                Text(MilestonesConfig.source)
                    .font(Theme.Typeface.micro)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            .ledgerSection(vertical: Theme.Spacing.md)
            LogDateRow(label: "Date", date: $draft.start, components: .date)
            if let birthDate {
                FormRow(label: "Age") {
                    Text(Format.ageShort(birth: birthDate, at: draft.start))
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
            }
        }
    }
}
