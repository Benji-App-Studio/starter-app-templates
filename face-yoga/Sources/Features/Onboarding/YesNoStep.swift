import SwiftUI

/// A picture with Yes and No under it. Both answers move on.
struct YesNoStep: View {
    let id: String
    let title: String
    let art: String
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var picks = 0

    var body: some View {
        StepScaffold(title: title) {
            BreathingArt(name: art, size: Theme.Size.heroArt, tint: .blush)
                .padding(.top, Theme.Spacing.md)
        } footer: {
            PrimaryButton(title: "Yes") { answer("yes") }
            PrimaryButton(title: "No", fill: Theme.surface, ink: Theme.accent) { answer("no") }
        }
        .sensoryFeedback(.selection, trigger: picks)
    }

    private func answer(_ value: String) {
        model.setAnswer(value, for: id)
        picks += 1
        onNext()
    }
}
