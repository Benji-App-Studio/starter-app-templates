import SwiftUI

/// Step 6: what they want to feel grateful for. Daily prompts lean on these afterwards.
struct FocusStep: View {
    let next: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        StepLayout(title: OnboardingConfig.focusTitle, subtitle: OnboardingConfig.multiSubtitle) {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(Focus.allCases) { focus in
                    OptionRow(title: focus.title, art: focus.art, isSelected: model.focuses.contains(focus), isMulti: true) {
                        toggle(focus)
                    }
                }
            }
        } actions: {
            PrimaryButton(title: "Continue", isEnabled: !model.focuses.isEmpty, action: next)
        }
        .sensoryFeedback(.selection, trigger: model.focuses)
    }

    private func toggle(_ focus: Focus) {
        if let index = model.focuses.firstIndex(of: focus) {
            model.focuses.remove(at: index)
        } else {
            model.focuses.append(focus)
        }
    }
}
