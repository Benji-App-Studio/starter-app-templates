import SwiftUI

/// Back, and how far along the first run is: one dot for each page, full for those that are done.
struct OnboardingBar: View {
    let step: OnboardingStep
    let back: () -> Void

    var body: some View {
        let steps = OnboardingStep.allCases
        let index = steps.firstIndex(of: step) ?? 0
        HStack {
            CircleIconButton(symbol: "chevron.left", label: "Back", action: back)
                .opacity(index == 0 ? 0 : 1)
                .disabled(index == 0)
                .accessibilityHidden(index == 0)
            Spacer()
            HStack(spacing: 7) {
                ForEach(steps.indices, id: \.self) { item in
                    Circle()
                        .fill(item <= index ? Theme.ink : Theme.ghost)
                        .frame(width: 8, height: 8)
                        .scaleEffect(item <= index ? 1 : 0.5)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Page \(index + 1) of \(steps.count)")
            Spacer()
            Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xxs)
    }
}
