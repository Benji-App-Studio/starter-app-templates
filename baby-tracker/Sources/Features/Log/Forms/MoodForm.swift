import SwiftUI

/// How the parent feels: time, eight faces and, if they like, how strongly.
struct MoodForm: View {
    @Bindable var draft: LogDraft

    var body: some View {
        FormGroup {
            LogDateRow(label: "Time", date: $draft.start)
            VStack(spacing: Theme.Spacing.md) {
                faces(Array(Mood.allCases.prefix(5)))
                faces(Array(Mood.allCases.dropFirst(5)))
            }
            .ledgerSection(vertical: Theme.Spacing.lg)
            .sensoryFeedback(.selection, trigger: draft.subtype)
            IntensityChoice(selection: $draft.intensity)
                .ledgerSection(vertical: Theme.Spacing.lg)
        }
    }

    private func faces(_ moods: [Mood]) -> some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(moods) { mood in
                ChoiceCircle(title: mood.title, icon: mood.icon, usesSymbol: false, isOn: draft.subtype == mood.rawValue, size: 54) {
                    draft.subtype = draft.subtype == mood.rawValue ? nil : mood.rawValue
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}
