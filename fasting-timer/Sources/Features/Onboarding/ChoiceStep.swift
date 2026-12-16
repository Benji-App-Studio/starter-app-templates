import SwiftUI

/// A single or multiple choice question. Selection is saved as it changes; Continue waits for one.
/// In multi choice an exclusive option ("None") clears the others and is cleared by them.
struct ChoiceStep: View {
    let id: String
    let title: String
    let subtitle: String?
    let options: [OnboardingOption]
    let allowsMany: Bool
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var selection: Set<String> = []
    @State private var changes = 0

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle ?? (allowsMany ? "Pick all that apply" : nil), placement: .bottom) {
            VStack(spacing: Theme.Spacing.optionGap) {
                ForEach(options) { option in
                    OptionRow(option: option, isSelected: selection.contains(option.id), allowsMany: allowsMany) {
                        toggle(option)
                    }
                }
            }
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: !selection.isEmpty, action: onNext)
        }
        .onAppear(perform: load)
        .sensoryFeedback(.selection, trigger: changes)
    }

    private func load() {
        selection = model.choices(id)
    }

    private func toggle(_ option: OnboardingOption) {
        if !allowsMany {
            selection = [option.id]
        } else if selection.contains(option.id) {
            selection.remove(option.id)
        } else if option.isExclusive {
            selection = [option.id]
        } else {
            let exclusive = Set(options.filter(\.isExclusive).map(\.id))
            selection.subtract(exclusive)
            selection.insert(option.id)
        }
        changes += 1
        let ordered = options.map(\.id).filter(selection.contains)
        model.setAnswer(ordered.isEmpty ? nil : ordered.joined(separator: ","), for: id)
    }
}
