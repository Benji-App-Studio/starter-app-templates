import SwiftUI

/// The three avatar intro pages: Kip's line, an accent title and a big avatar on rays.
struct AvatarShowcaseStep: View {
    let bubble: String
    let title: String
    /// Which of the person's own avatars, by `OnboardingConfig.avatars(for:)`.
    let place: Int
    @Environment(AppModel.self) private var model

    var body: some View {
        QuestionPage(bubble: bubble, title: title, pose: .talk) {
            AvatarHero(avatar: OnboardingConfig.avatars(for: model.profile.sex)[place])
                .racked(2)
        }
    }
}
