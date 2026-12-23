import SwiftUI

/// Step 5: why they journal. Several can be picked; taps toggle.
struct ReasonsStep: View {
    let next: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        StepLayout(title: OnboardingConfig.reasonsTitle, subtitle: OnboardingConfig.multiSubtitle) {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(OnboardingConfig.reasons, id: \.self) { reason in
                    OptionRow(title: reason, isSelected: model.reasons.contains(reason), isMulti: true) {
                        toggle(reason)
                    }
                }
            }
        } actions: {
            PrimaryButton(title: "Continue", isEnabled: !model.reasons.isEmpty, action: next)
        }
        .sensoryFeedback(.selection, trigger: model.reasons)
    }

    private func toggle(_ reason: String) {
        if let index = model.reasons.firstIndex(of: reason) {
            model.reasons.remove(at: index)
        } else {
            model.reasons.append(reason)
        }
    }
}
