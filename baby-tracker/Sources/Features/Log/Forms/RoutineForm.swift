import SwiftUI

/// A routine for the baby or the parent: what it was, when, and notes.
struct RoutineForm<Value: Choice>: View {
    @Bindable var draft: LogDraft
    let options: [Value]

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: Theme.Spacing.md) {
                ForEach(options) { option in
                    ChoiceCircle(title: option.title, icon: option.icon, usesSymbol: option.usesSymbol,
                                 isOn: draft.subtype == option.rawValue) {
                        draft.subtype = draft.subtype == option.rawValue ? nil : option.rawValue
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: draft.subtype)
            FormGroup { DateRow(label: "Time", date: $draft.start) }
        }
    }
}
