import SwiftUI

/// "Losing 7 kg is a realistic target": Kip on rays, the line keyed to the target weight.
struct RealisticStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let profile = model.profile
        let change = OnboardingWeightChange(currentKg: profile.weightKg, targetKg: profile.targetKg)
        SpeechPage(
            text: change.isSteady
                ? OnboardingConfig.realisticSteady
                : OnboardingConfig.realistic(change: change.amount(model.units), lose: change.isLoss),
            pose: .flex,
            rays: true
        )
    }
}
