import SwiftUI

/// The first page: the two mascots in a field and "Congratulations!".
struct WelcomeStep: View {
    let onContinue: () -> Void

    var body: some View {
        ScenePage(
            art: .duoWelcome,
            title: "Congratulations!",
            message: "Quitting smoking is one of the best decisions you can make for yourself.",
            artSize: Theme.Size.heroLarge,
            buttonTitle: "Let's go!",
            onContinue: onContinue
        )
        .background { SkyBackground(showsHills: true) }
    }
}
