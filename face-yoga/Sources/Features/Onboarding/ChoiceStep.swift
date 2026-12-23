import SwiftUI

/// A question with answer cards. One-answer questions have no button: the picked card lights up
/// and the quiz moves on. Several-answer questions keep a Continue button, and an exclusive
/// option ("None of the above") clears the others and is cleared by them.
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
    @State private var isLeaving = false

    private var leadingSize: CGFloat {
        if options.contains(where: { $0.art != nil }) { return Theme.Size.thumb }
        return options.contains { $0.icon != nil } ? Theme.Size.optionIcon : Theme.Size.iconWell
    }

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle) {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(options) { option in
                    OptionRow(option: option, isSelected: selection.contains(option.id), isSquare: allowsMany,
                              showsCheck: allowsMany, leadingSize: leadingSize) { toggle(option) }
                }
            }
            .disabled(isLeaving)
        } footer: {
            if allowsMany {
                PrimaryButton(title: "Continue", isEnabled: !selection.isEmpty, action: onNext)
            }
        }
        .onAppear { selection = model.choices(id) }
        .sensoryFeedback(.selection, trigger: changes)
    }

    private func toggle(_ option: OnboardingOption) {
        if !allowsMany {
            selection = [option.id]
        } else if selection.contains(option.id) {
            selection.remove(option.id)
        } else if option.isExclusive {
            selection = [option.id]
        } else {
            selection.subtract(options.filter(\.isExclusive).map(\.id))
            selection.insert(option.id)
        }
        changes += 1
        let ordered = options.map(\.id).filter(selection.contains)
        model.setAnswer(ordered.isEmpty ? nil : ordered.joined(separator: ","), for: id)
        if !allowsMany { leave() }
    }

    /// Lets the highlight show for a moment, then moves on.
    private func leave() {
        isLeaving = true
        Task {
            try? await Task.sleep(for: Motion.answerHold)
            onNext()
        }
    }
}
