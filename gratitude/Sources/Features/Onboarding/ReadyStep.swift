import SwiftUI

/// Step 9: what the app holds for them, then Done hands over to the paywall.
struct ReadyStep: View {
    let finish: () -> Void
    @Environment(AppModel.self) private var model
    @State private var isDone = false

    var body: some View {
        StepLayout(title: OnboardingConfig.readyTitle(name: model.name.trimmingCharacters(in: .whitespaces))) {
            ArtImage("art-celebrate", height: Theme.Size.smallArt + 40)
                .frame(maxWidth: .infinity)
            VStack(spacing: Theme.Spacing.lg) {
                ForEach(OnboardingConfig.readyPoints, id: \.title) { point in
                    BenefitRow(art: point.art, title: point.title, detail: point.detail)
                }
            }
        } actions: {
            PrimaryButton(title: "Done") {
                isDone = true
                finish()
            }
        }
        .sensoryFeedback(.success, trigger: isDone)
    }
}
