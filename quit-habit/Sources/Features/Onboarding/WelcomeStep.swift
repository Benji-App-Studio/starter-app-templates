import SwiftUI

/// The first page: the app's name at the top, "Congratulations!" in a bubble, and Nimbus and Pip on
/// the hill.
struct WelcomeStep: View {
    let onContinue: () -> Void

    var body: some View {
        ChatStep(
            showsBrand: true,
            lines: [ChatLine(title: "Congratulations!", text: "Quitting smoking is one of the best decisions you can make for yourself.")],
            art: .duoWelcome,
            artHeight: Theme.Size.heroLarge,
            buttonTitle: "Let's go!",
            onContinue: onContinue
        )
    }
}
