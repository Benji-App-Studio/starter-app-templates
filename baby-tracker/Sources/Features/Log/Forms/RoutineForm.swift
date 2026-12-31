import SwiftUI

/// A routine for the baby or the parent: what it was and when.
struct RoutineForm<Value: Choice>: View {
    @Bindable var draft: LogDraft
    let options: [Value]

    var body: some View {
        FormGroup {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: Theme.Spacing.md) {
                ForEach(options) { option in
                    ChoiceCircle(title: option.title, icon: option.icon,
                                 isOn: draft.subtype == option.rawValue) {
                        draft.subtype = draft.subtype == option.rawValue ? nil : option.rawValue
                    }
                }
            }
            .formBlock(vertical: Theme.Spacing.lg)
            .sensoryFeedback(.selection, trigger: draft.subtype)
            LogDateRow(label: "Time", date: $draft.start)
        }
    }
}
