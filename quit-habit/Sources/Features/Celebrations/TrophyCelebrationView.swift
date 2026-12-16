import SwiftUI

/// "You won this trophy by…" — the badge rises in, with the date, Share and Close.
struct TrophyCelebrationView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let trophy: Trophy
    let date: Date
    let onClose: () -> Void
    @State private var shown = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            HStack {
                Spacer()
                ShareLink(item: "I just won the trophy \"\(trophy.title)\" on \(AppConfig.name)!") {
                    Image(systemName: "square.and.arrow.up")
                        .font(.body.weight(.semibold))
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                }
                .foregroundStyle(Theme.onCelebration)
                .accessibilityLabel("Share")
            }
            Spacer(minLength: 0)
            TrophyBadge(art: trophy.art, size: Theme.Size.trophyLarge)
                .scaleEffect(shown || reduceMotion ? 1 : 0.85)
                .opacity(shown ? 1 : 0)
            VStack(spacing: Theme.Spacing.sm) {
                Text(trophy.title)
                    .font(Theme.Typeface.display)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Text("You won this trophy by \(trophy.reason)")
                    .font(Theme.Typeface.body)
                    .multilineTextAlignment(.center)
                    .opacity(0.85)
                Text(date.formatted(date: .long, time: .omitted))
                    .font(Theme.Typeface.small)
                    .opacity(0.7)
            }
            .foregroundStyle(Theme.onCelebration)
            Spacer(minLength: 0)
            Button("Close", action: onClose)
                .font(Theme.Typeface.flowButton)
                .foregroundStyle(Theme.onCelebration)
                .padding(.horizontal, Theme.Spacing.xl)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
                .buttonStyle(PressStyle())
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
        .background { CelebrationBackground() }
        .sensoryFeedback(.success, trigger: shown)
        .onAppear(perform: reveal)
    }

    private func reveal() {
        withAnimation(Motion.reduced(Motion.reveal, reduceMotion: reduceMotion)) {
            shown = true
        }
    }
}
