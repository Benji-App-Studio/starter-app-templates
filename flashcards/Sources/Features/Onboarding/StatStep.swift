import SwiftUI

/// Simple arithmetic, not a claim: a steady pace adds up.
struct StatStep: View {
    @Environment(AppModel.self) private var model
    let next: () -> Void

    private var noun: String { model.answer("goal") == "languages" ? "words" : "terms" }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            CenteredScroll(alignment: .leading, spacing: Theme.Spacing.lg) {
                Spacer(minLength: 0)
                Image("art-badge")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .accessibilityHidden(true)
                StatementText(parts: [
                    ("Twenty cards a day adds up to ", false),
                    ("1,800 new \(noun)", true),
                    (" in three months", false),
                ])
                Text("About ten minutes a day. Reviews keep each one from fading.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                Spacer(minLength: 0)
            }
            PrimaryButton(title: "Continue", action: next)
                .padding(.horizontal, Theme.Spacing.gutter)
        }
        .padding(.bottom, Theme.Spacing.md)
        .background { SoftGlow(size: 380).offset(y: -40) }
    }
}
