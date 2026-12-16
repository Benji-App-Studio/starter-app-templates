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
            // The badge and words fit as they are, or scroll between Share and Close at the largest
            // text sizes instead of being cut off.
            ViewThatFits(in: .vertical) {
                story
                ScrollView { story }
                    .scrollBounceBehavior(.basedOnSize)
            }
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

    private var story: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer(minLength: 0)
            TrophyBadge(art: trophy.art, size: Theme.Size.trophyLarge)
                .scaleEffect(shown || reduceMotion ? 1 : 0.85)
                .opacity(shown ? 1 : 0)
            VStack(spacing: Theme.Spacing.sm) {
                Text(trophy.title)
                    .font(Theme.Typeface.display)
                    .accessibilityAddTraits(.isHeader)
                Text("You won this trophy by \(trophy.reason)")
                    .font(Theme.Typeface.body)
                    .opacity(0.85)
                Text(date.formatted(date: .long, time: .omitted))
                    .font(Theme.Typeface.small)
                    .opacity(0.7)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Theme.onCelebration)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
    }

    private func reveal() {
        withAnimation(Motion.reduced(Motion.reveal, reduceMotion: reduceMotion)) {
            shown = true
        }
    }
}
