import SwiftUI

/// Step 1: a wave draws across the screen above four short lines, each with
/// one word in serif italic, then three plain facts about what is inside.
struct WelcomeStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn: CGFloat = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.section) {
            WaveLine()
                .trim(from: 0, to: reduceMotion ? 1 : drawn)
                .stroke(LinearGradient(colors: [Theme.Dusk.lilac.opacity(0.4), .white, Theme.Dusk.peach],
                                       startPoint: .leading, endPoint: .trailing),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .frame(height: 140)
            .padding(.horizontal, -Theme.Spacing.gutter)
            .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xxs) {
                line("Stress", "less")
                line("Sleep", "better")
                line("More", "energy")
                line("Feel", "steady")
            }
            .accessibilityElement(children: .combine)
            facts
        }
        .onAppear {
            withAnimation(Motion.draw) { drawn = 1 }
        }
    }

    private func line(_ plain: String, _ italic: String) -> some View {
        let lead = Text(plain + " ").font(.system(.largeTitle, weight: .semibold))
        let tail = Text(italic).font(Theme.Typeface.emphasis)
        return Text("\(lead)\(tail)")
            .foregroundStyle(Theme.Dusk.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    private var facts: some View {
        HStack(spacing: 0) {
            fact("\(Catalog.exercises.count)", "exercises")
            divider
            fact("3–5", "minutes a day")
            divider
            fact("100%", "offline")
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var divider: some View {
        Rectangle()
            .fill(Theme.Dusk.cardStroke)
            .frame(width: 1)
            .padding(.vertical, Theme.Spacing.xxs)
    }

    private func fact(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(Theme.Typeface.title3.monospacedDigit())
                .foregroundStyle(Theme.Dusk.ink)
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.Dusk.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
