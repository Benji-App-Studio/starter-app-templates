import SwiftUI

/// The question that pauses the loader: "What is the role of a dog in your life?". It sits on a
/// centred card over the loader, and a tap answers it.
struct RoleSheet: View {
    let onAnswer: (String) -> Void

    @State private var picked: String?

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Mascot(pose: .paw, size: Theme.Size.cardArt)
            Text(OnboardingConfig.roleQuestion)
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(OnboardingConfig.roleOptions) { option in
                    OptionRow(option: option, isSelected: picked == option.id) {
                        guard picked == nil else { return }
                        picked = option.id
                        onAnswer(option.id)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .sensoryFeedback(.selection, trigger: picked)
    }
}
