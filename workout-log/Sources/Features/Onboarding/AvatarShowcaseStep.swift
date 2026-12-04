import SwiftUI

/// The three avatar intro pages: Kip's line, an accent title and a big avatar on rays.
struct AvatarShowcaseStep: View {
    let bubble: String
    let title: String
    let avatar: Int

    var body: some View {
        QuestionPage(bubble: bubble, title: title, pose: .talk) {
            AvatarHero(avatar: avatar)
        }
    }
}
