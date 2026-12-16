import SwiftUI

/// Steps 2 to 5: a visual and a short statement.
struct StatementStep: View {
    let step: OnboardingStep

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
                    RayBurst(color: Theme.Dusk.peach)
                    Image("art-orb")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 210, height: 210)
                        .blendMode(.screen)
                }
                .frame(width: 240, height: 240)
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
