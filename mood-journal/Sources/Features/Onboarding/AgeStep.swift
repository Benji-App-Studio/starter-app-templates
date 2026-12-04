import SwiftUI

/// "Select your age": one tap picks and moves on, as in the reference app.
struct AgeStep: View {
    @Environment(AppModel.self) private var model
    @State private var picked: String?
    @State private var advancing = false
    let next: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                OnboardingTitle(title: OnboardingConfig.ageTitle)
                    .padding(.bottom, Theme.Spacing.sm)
                ForEach(OnboardingConfig.ages, id: \.self) { age in
                    Button { pick(age) } label: {
                        HStack {
                            Text(age)
                                .font(Theme.Typeface.headline)
                            Spacer()
                            Image(systemName: picked == age ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(picked == age ? Theme.onPlum : Theme.hairline)
                        }
                        .foregroundStyle(picked == age ? Theme.onPlum : Theme.ink)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .frame(minHeight: Theme.Size.primaryButton)
                        .background(picked == age ? Theme.plum : Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(picked == age ? .isSelected : [])
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
        }
        .animation(Motion.quick, value: picked)
        .sensoryFeedback(.selection, trigger: picked)
        .onAppear { picked = model.ageRange }
    }

    private func pick(_ age: String) {
        guard !advancing else { return }
        advancing = true
        picked = age
        model.ageRange = age
        Task {
            try? await Task.sleep(for: .milliseconds(280))
            next()
        }
    }
}
