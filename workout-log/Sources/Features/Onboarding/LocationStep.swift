import SwiftUI

/// "Where do you usually train?": picking a place ticks its usual equipment on the next page.
/// Only a changed answer re-seeds the equipment, so edits made there survive going back.
struct LocationStep: View {
    @Environment(AppModel.self) private var model
    @State private var before: String?

    var body: some View {
        QuestionPage(bubble: OnboardingConfig.location.bubble) {
            ChoiceList(question: OnboardingConfig.location) { location in
                guard location != before || model.answer(ProfileKey.equipment) == nil else { return }
                before = location
                let items = OnboardingConfig.equipmentForLocation[location] ?? []
                model.setAnswer(items.joined(separator: ","), for: ProfileKey.equipment)
            }
        }
        .onAppear { before = model.answer(ProfileKey.location) }
    }
}
