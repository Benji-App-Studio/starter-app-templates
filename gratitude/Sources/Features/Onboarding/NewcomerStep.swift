import SwiftUI

/// Step 4: a single choice that moves on by itself once the tick has been seen.
struct NewcomerStep: View {
    let next: () -> Void
    @Environment(AppModel.self) private var model
    @State private var picked: Bool?

    var body: some View {
        StepLayout(title: OnboardingConfig.newTitle(name: model.name.trimmingCharacters(in: .whitespaces))) {
            ArtImage("art-hill", height: Theme.Size.heroArt)
                .frame(maxWidth: .infinity)
            VStack(spacing: Theme.Spacing.sm) {
                OptionRow(title: OnboardingConfig.newYes, art: "icon-seedling", isSelected: picked == true) { choose(true) }
                OptionRow(title: OnboardingConfig.newNo, art: "icon-tree", isSelected: picked == false) { choose(false) }
            }
        } actions: {
            EmptyView()
        }
        .sensoryFeedback(.selection, trigger: picked)
        .onAppear { picked = model.isNewToJournaling }
        .task(id: picked) {
            guard let picked, picked != model.isNewToJournaling || model.isNewToJournaling == nil else { return }
            try? await Task.sleep(for: Motion.answerHold)
            guard !Task.isCancelled else { return }
            model.isNewToJournaling = picked
            next()
        }
    }

    private func choose(_ value: Bool) {
        if picked == value, model.isNewToJournaling == value {
            next()
        } else {
            picked = value
        }
    }
}
