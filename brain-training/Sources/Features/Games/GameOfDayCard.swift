import SwiftUI

/// "Your daily game": the featured game, free for everyone on its day, with the time until the
/// next one and a Play key. The whole card is the link; Play is its label.
struct GameOfDayCard: View {
    let game: GameKind
    let best: Int

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Text beside the art normally; art on top at accessibility sizes so every word stays whole.
    private var cardLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.md))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.sm))
    }

    /// The two pills side by side, or stacked when they don't fit.
    private var pillsLayout: AnyLayout {
        typeSize >= .xxxLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            cardLayout {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Your daily game")
                        .font(Theme.Typeface.hero)
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(game.tagline)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !typeSize.isAccessibilitySize {
                    Spacer(minLength: 0)
                }
                Image(decorative: game.artName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.smallArt + Theme.Spacing.lg, height: Theme.Size.smallArt + Theme.Spacing.lg)
                    .rotationEffect(.degrees(-6))
            }
            pillsLayout {
                pill(symbol: game.category.symbol) {
                    Text(game.title)
                }
                pill(symbol: "clock.fill") {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text(Self.untilTomorrow(from: context.date), format: .time(pattern: .hourMinuteSecond))
                            .monospacedDigit()
                    }
                }
                .accessibilityLabel("Next daily game at midnight")
            }
            HStack(spacing: Theme.Spacing.md) {
                Text(best > 0 ? "Best \(best.formatted())" : (game.isFree ? "Free to play" : "Free for everyone today"))
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Text("Play")
                    .font(Theme.Typeface.button)
                    .foregroundStyle(game.category.tile)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .background(.white, in: .capsule)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .background(game.category.tileGradient, in: .rect(cornerRadius: Theme.Radius.tile))
        .overlay(alignment: .topTrailing) {
            Circle()
                .fill(.white.opacity(0.08))
                .frame(width: 180, height: 180)
                .offset(x: 60, y: -70)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .clipShape(.rect(cornerRadius: Theme.Radius.tile))
        .contentShape(.rect(cornerRadius: Theme.Radius.tile))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Your daily game, \(game.title). \(game.tagline)")
    }

    /// A frosted pill on the card: a symbol and a short value.
    private func pill<Content: View>(symbol: String, @ViewBuilder content: () -> Content) -> some View {
        Label {
            content()
        } icon: {
            Image(systemName: symbol)
        }
        .font(Theme.Typeface.small.weight(.semibold))
        .foregroundStyle(.white)
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xs)
        .background(.white.opacity(0.18), in: .capsule)
    }

    /// Time left until the next daily game (local midnight).
    private static func untilTomorrow(from date: Date) -> Duration {
        let calendar = Calendar.current
        let midnight = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: date) ?? date)
        return .seconds(max(0, Int(midnight.timeIntervalSince(date))))
    }
}
