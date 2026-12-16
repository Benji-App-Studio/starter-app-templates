import SwiftUI

/// A single or multiple choice question. Selection is saved as it changes; Continue waits for one.
/// Multiple choice adds "None of the above" under the button, which answers "none" and moves on.
struct ChoiceStep: View {
    let id: String
    let title: String
    let subtitle: String?
    var pose: MascotPose?
    let options: [OnboardingOption]
    let allowsMany: Bool
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var selection: Set<String> = []
    @State private var changes = 0

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle) {
            VStack(spacing: Theme.Spacing.sm) {
                if let pose {
                    Mascot(pose: pose, size: Theme.Size.stepArt)
                        .frame(maxWidth: .infinity)
                }
                ForEach(options) { option in
                    OptionRow(option: option, isSelected: selection.contains(option.id), isSquare: allowsMany) {
                        toggle(option)
                    }
                }
            }
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: !selection.isEmpty, showsChevron: true, action: onNext)
            if allowsMany {
                LinkButton(title: "None of the above", action: chooseNone)
            }
        }
        .onAppear { selection = model.choices(id).subtracting(["none"]) }
        .sensoryFeedback(.selection, trigger: changes)
    }

    private func toggle(_ option: OnboardingOption) {
        if !allowsMany {
            selection = [option.id]
        } else if selection.contains(option.id) {
            selection.remove(option.id)
        } else {
            selection.insert(option.id)
        }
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
