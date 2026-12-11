import SwiftUI

/// Goals in the person's own words, up to 250 characters with a live count.
struct GoalsStep: View {
    let step: OnboardingStep
    @Binding var goals: String
    @FocusState private var isFocused: Bool

    private let limit = OnboardingConfig.goalsLimit

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                StepHeading(title: step.title, subtitle: step.subtitle)
                VStack(alignment: .trailing, spacing: Theme.Spacing.xs) {
                    TextField("I want to…", text: $goals, axis: .vertical)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(5...8)
                        .focused($isFocused)
                        .padding(Theme.Spacing.md)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.control)
                                .strokeBorder(isFocused ? Theme.action : Theme.hairline, lineWidth: isFocused ? 1.5 : 1)
                        }
                        .animation(Motion.quick, value: isFocused)
                    Text("\(goals.count)/\(limit)")
                        .font(Theme.Typeface.caption)
                        .monospacedDigit()
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.numericText())
                        .animation(Motion.quick, value: goals.count)
                        .accessibilityLabel("\(goals.count) of \(limit) characters")
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: goals) { _, new in
            if new.count > limit { goals = String(new.prefix(limit)) }
        }
        .onAppear { isFocused = true }
    }
}
