import SwiftUI

/// "Bothered by any of these before your period?": a multi-select list. Selected rows turn solid
/// pink with a white check; "None of these" clears the others and the others clear it.
struct PMSStep: View {
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @State private var selected: Set<String> = []

    var body: some View {
        StepScaffold(primaryTitle: "Next", primaryEnabled: !selected.isEmpty, onPrimary: next) {
            VStack(spacing: Theme.Spacing.sm) {
                StepTitle(title: "Bothered by any of these before your period?")
                    .padding(.bottom, Theme.Spacing.sm)
                ForEach(CycleConfig.pmsOptions) { option in
                    SelectRow(title: option.title, isSelected: selected.contains(option.id)) {
                        toggle(option.id)
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selected)
        .onAppear { selected = model.choices(AnswerKey.pms) }
    }

    private func toggle(_ id: String) {
        if selected.contains(id) {
            selected.remove(id)
        } else if id == "none" {
            selected = ["none"]
        } else {
            selected.remove("none")
            selected.insert(id)
        }
    }

    private func next() {
        model.setAnswer(selected.sorted().joined(separator: ","), for: AnswerKey.pms)
        onNext()
    }
}
