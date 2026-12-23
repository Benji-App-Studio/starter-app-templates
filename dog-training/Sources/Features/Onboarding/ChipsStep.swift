import SwiftUI

/// Known commands as pills that wrap across the screen. Several can be picked; "None of the above"
/// answers "none" and moves on.
struct ChipsStep: View {
    let id: String
    let title: String
    let subtitle: String?
    let options: [OnboardingOption]
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var selection: Set<String> = []
    @State private var changes = 0

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle) {
            FlowLayout(spacing: Theme.Spacing.xs) {
                ForEach(options) { option in
                    Chip(title: option.title, isSelected: selection.contains(option.id), showsCheck: true) { toggle(option.id) }
                }
            }
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: !selection.isEmpty, showsChevron: true, action: onNext)
            LinkButton(title: "None of the above", action: chooseNone)
        }
        .onAppear { selection = model.choices(id).subtracting(["none"]) }
        .sensoryFeedback(.selection, trigger: changes)
    }

    private func toggle(_ option: String) {
        if selection.contains(option) { selection.remove(option) } else { selection.insert(option) }
        changes += 1
        let ordered = options.map(\.id).filter(selection.contains)
        model.setAnswer(ordered.isEmpty ? nil : ordered.joined(separator: ","), for: id)
    }

    private func chooseNone() {
        selection = []
        model.setAnswer("none", for: id)
        onNext()
    }
}
