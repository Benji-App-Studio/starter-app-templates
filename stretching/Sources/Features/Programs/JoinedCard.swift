import SwiftUI

/// The success card shown in the join sheet once a program starts.
struct JoinedCard: View {
    let program: StretchProgram
    let onDone: () -> Void
    @State private var appeared = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            PoseArt(art: "noa-cheer")
                .frame(maxHeight: 260)
            VStack(spacing: Theme.Spacing.xs) {
                Text("You're in")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("\(program.title) is now your program. Your next day is waiting on Home.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            PrimaryButton(title: "Let's go", action: onDone)
        }
        .padding(Theme.Spacing.gutter)
        .sensoryFeedback(.success, trigger: appeared) { _, new in new }
        .onAppear { appeared = true }
    }
}
