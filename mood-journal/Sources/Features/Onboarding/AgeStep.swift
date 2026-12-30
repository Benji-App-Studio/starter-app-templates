import SwiftUI

/// "Select your age": one tap picks and moves on.
struct AgeStep: View {
    @Environment(AppModel.self) private var model
    @State private var picked: String?
    @State private var advancing = false
    let next: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xs) {
                OnboardingTitle(title: OnboardingConfig.ageTitle)
                    .padding(.bottom, Theme.Spacing.md)
                ForEach(Array(OnboardingConfig.ages.enumerated()), id: \.element) { offset, age in
                    let isOn = picked == age
                    Button { pick(age) } label: {
                        HStack(spacing: Theme.Spacing.md) {
                            ZStack {
                                Circle()
                                    .strokeBorder(isOn ? Theme.plum : Theme.plum.opacity(0.3), lineWidth: 2.5)
                                if isOn {
                                    Circle().fill(Theme.plum).padding(5)
                                        .transition(.scale)
                                }
                            }
                            .frame(width: Theme.Size.radio, height: Theme.Size.radio)
                            Text(age)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            Spacer()
                        }
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.optionRow)
                        .background(Theme.card.shadow(Theme.Shadow.card), in: .rect(cornerRadius: Theme.Radius.card))
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                    .reveal(offset + 1)
                }
            }
            .frame(maxWidth: Theme.Size.narrowColumn)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
            .frame(maxWidth: .infinity)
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
