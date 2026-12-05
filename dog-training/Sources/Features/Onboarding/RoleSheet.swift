import SwiftUI

/// The question that pauses the loader: "What is the role of a dog in your life?". A tap answers it.
struct RoleSheet: View {
    let onAnswer: (String) -> Void

    @State private var picked: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            Text(OnboardingConfig.roleQuestion)
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(OnboardingConfig.roleOptions) { option in
                    OptionRow(option: option, isSelected: picked == option.id) {
                        picked = option.id
                        onAnswer(option.id)
                    }
                }
            }
        }
        .padding(Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .presentationDetents([.medium, .large])
        .presentationBackground(Theme.background)
        .sensoryFeedback(.selection, trigger: picked)
    }
}
