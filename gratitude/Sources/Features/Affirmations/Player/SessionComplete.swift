import SwiftUI

/// The end of a session: a medal, the count, and (unless switched off) a nudge to write in the journal.
struct SessionComplete: View {
    let count: Int
    let close: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer(minLength: Theme.Spacing.md)
            ArtImage("art-medal")
                .frame(maxHeight: 200)
            VStack(spacing: Theme.Spacing.xs) {
                Text("Session complete")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                Text("You listened to \(count) \(count == 1 ? "affirmation" : "affirmations"). Let them stay with you today.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            if !model.hidesSessionNudge {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Label("Carry the feeling into your journal", systemImage: "book.closed")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(.white)
                    Text("Write one line about what you are grateful for right now.")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(.white.opacity(0.75))
                    Button("Don't show this again") {
                        model.hidesSessionNudge = true
                    }
                    .font(Theme.Typeface.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .frame(minHeight: Theme.Size.tapTarget)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Theme.Spacing.md)
                .background(.white.opacity(0.1), in: .rect(cornerRadius: Theme.Radius.card))
                .transition(.opacity)
            }
            Spacer(minLength: Theme.Spacing.md)
            VStack(spacing: Theme.Spacing.xs) {
                if !model.hidesSessionNudge {
                    PrimaryButton(title: "Write in my journal") {
                        close()
                        Task {
                            // Let the player finish closing before the editor sheet opens.
                            try? await Task.sleep(for: .milliseconds(450))
                            router.writeEntry()
                        }
                    }
                }
                TextLinkButton(title: "Done", action: close)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
        .animation(Motion.quick, value: model.hidesSessionNudge)
    }
}
