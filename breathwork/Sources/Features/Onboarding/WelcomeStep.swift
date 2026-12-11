import SwiftUI

/// Step 1: a wave draws across the screen above four short lines.
struct WelcomeStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn: CGFloat = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.section) {
            WaveLine()
                .trim(from: 0, to: reduceMotion ? 1 : drawn)
                .stroke(LinearGradient(colors: [Theme.Dusk.lilac, Theme.Dusk.coral], startPoint: .leading, endPoint: .trailing),
                        style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .frame(height: 150)
                .padding(.horizontal, -Theme.Spacing.gutter)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                line("Stress", "less")
                line("Sleep", "better")
                line("More", "energy")
                line("Feel", "steady")
            }
            .accessibilityElement(children: .combine)
            Text("Breathing exercises that take a few minutes and work anywhere, offline.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.Dusk.secondary)
                .multilineTextAlignment(.center)
        }
        .onAppear {
            withAnimation(Motion.draw) { drawn = 1 }
        }
    }

    private func line(_ plain: String, _ italic: String) -> some View {
        let lead = Text(plain + " ").font(Theme.Typeface.display)
        let tail = Text(italic).font(.system(.title, design: .serif, weight: .regular).italic())
        return Text("\(lead)\(tail)")
            .foregroundStyle(Theme.Dusk.ink)
    }
}
