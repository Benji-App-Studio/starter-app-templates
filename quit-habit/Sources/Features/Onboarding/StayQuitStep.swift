import SwiftUI

/// Shown when the quit date has already passed.
struct StayQuitStep: View {
    let onContinue: () -> Void

    var body: some View {
        ScenePage(
            art: .exPath,
            title: "Stay a non-smoker",
            message: "You quit smoking, congratulations! It can be a bumpy road sometimes. With Clearstreak, you put the odds on your side:",
            bullets: [
                "See what quitting really changes, like the money you save",
                "Learn what to expect and how to handle it",
                "Use the toolbox to get through every craving",
            ],
            onContinue: onContinue
        )
    }
}
