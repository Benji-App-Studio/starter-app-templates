import SwiftUI

/// Steps 2 to 5: a visual and a short statement.
struct StatementStep: View {
    let step: OnboardingStep
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.section) {
            switch step {
            case .essential:
                BenefitPills()
                StepText(lead: "How you breathe", emphasis: "shapes how you feel",
                         detail: "Breath is the one part of your nervous system you can steer on purpose.")
            case .shallow:
                StepText(lead: "Most of us breathe", emphasis: "too fast and too shallow",
                         detail: "It keeps the body braced: more stress, tired days and restless nights.")
                BenefitPills(tumbled: true)
            case .fewMinutes:
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [Theme.Dusk.coral.opacity(0.5), .clear],
                                             center: .center, startRadius: 4, endRadius: 110))
                        .frame(width: 220, height: 220)
                    Image(systemName: "wind")
                        .font(.system(size: 64, weight: .medium))
                        .foregroundStyle(Theme.Dusk.ink)
                }
                .accessibilityHidden(true)
                StepText(lead: "The good news:", emphasis: "a few minutes a day",
                         detail: "Short sessions you actually do beat long ones you skip. Most here take three to five minutes.")
            case .unwind:
                Image("art-unwind")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 300)
                    .clipShape(.rect(cornerRadius: Theme.Radius.card))
                    .accessibilityHidden(true)
                StepText(lead: "Longer breaths out", emphasis: "help you settle",
                         detail: "A slow exhale nudges the body toward rest. Most people notice it within a few breaths.")
            default:
                EmptyView()
            }
        }
    }
}
