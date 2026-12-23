import SwiftUI

/// "Splendid!" after an entry: the current streak and the total, or a challenge day completed.
struct CelebrationView: View {
    let celebration: Celebration
    let done: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer(minLength: Theme.Spacing.md)
            ArtImage(art)
                .frame(maxHeight: 220)
                .scaleEffect(isShown || reduceMotion ? 1 : 0.92)
                .opacity(isShown ? 1 : 0)
            VStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: Theme.Spacing.sm) {
                ForEach(Array(stats.enumerated()), id: \.offset) { index, stat in
                    StatTile(value: stat.value, label: stat.label, symbol: stat.symbol, tint: Theme.Pastel.at(index + 1))
                        .opacity(isShown ? 1 : 0)
                        .offset(y: isShown || reduceMotion ? 0 : Motion.rise)
                        .animation(Motion.staggered(index + 1), value: isShown)
                }
            }
            Spacer(minLength: Theme.Spacing.md)
            PrimaryButton(title: "Done", action: done)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
        .background(Backdrop())
        .navigationBarBackButtonHidden()
        .sensoryFeedback(.success, trigger: isShown)
        .onAppear {
            withAnimation(Motion.screen) { isShown = true }
        }
    }

    private var art: String {
        switch celebration {
        case .entry: "art-first-entry"
        case .challengeDay: "art-day-done"
        }
    }

    private var title: String {
        switch celebration {
        case .entry(let name, _, _): name.isEmpty ? "Splendid!" : "Splendid, \(name)!"
        case .challengeDay(let day, _, _): "Day \(day) completed!"
        }
    }

    private var message: String {
        switch celebration {
        case .entry(_, _, let total):
            total == 1 ? "You wrote your first entry. That's how a habit begins." : "Another good thing, kept. Keep the streak going tomorrow."
        case .challengeDay(let day, let total, _):
            day >= total ? "You finished the whole challenge. Well done." : "Day \(day + 1) unlocks tomorrow. See you then."
        }
    }

    private var stats: [(value: Int, label: String, symbol: String)] {
        switch celebration {
        case .entry(_, let streak, let total):
            [(streak, streak == 1 ? "day streak" : "days streak", "flame.fill"), (total, total == 1 ? "entry" : "entries", "book.closed.fill")]
        case .challengeDay(let day, let total, let streak):
            [(day, "of \(total) days", "trophy.fill"), (streak, streak == 1 ? "day streak" : "days streak", "flame.fill")]
        }
    }
}
