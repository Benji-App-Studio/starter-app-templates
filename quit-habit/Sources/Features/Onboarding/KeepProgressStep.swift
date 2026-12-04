import SwiftUI

/// Replaces the reference's sign-up: no account, everything stays on this iPhone.
struct KeepProgressStep: View {
    let name: String
    let onContinue: () -> Void

    var body: some View {
        ScenePage(
            art: .nimbusThumbs,
            title: "Your journey has just begun!",
            message: "Everything you log stays on this iPhone, \(name). No account, no password, nothing to remember.",
            bullets: ["Your plan is ready in a moment", "Change any answer later in Settings"],
            onContinue: onContinue
        )
    }
}
