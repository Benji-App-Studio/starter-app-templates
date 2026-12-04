import SwiftUI

/// Replaces the reference's community page: the Circle and Diary are the person's own space.
struct CircleValueStep: View {
    let onContinue: () -> Void

    var body: some View {
        ScenePage(
            art: .circleCampfire,
            title: "A space that's yours",
            message: "Write about your journey in the Circle, keep your memories in the Diary, and look back on how far you've come.",
            onContinue: onContinue
        )
    }
}
