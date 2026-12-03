import SwiftUI

/// Cue, routine, reward: three boxes joined by dashed arrows, with a trophy on the last.
struct HabitLoopDiagram: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            box("Cue", Theme.sky)
            arrow
            box("Routine", Theme.leaf.opacity(0.75))
            arrow
            box("Reward", Theme.leaf)
                .overlay(alignment: .bottomTrailing) {
                    Art("spot-trophy", height: 44).offset(x: 24, y: 12)
                }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("A cue leads to a routine, which leads to a reward.")
    }

    private func box(_ text: String, _ color: Color) -> some View {
        Text(text)
            .font(Theme.Typeface.headline)
            .foregroundStyle(.white)
            .frame(width: 140, height: 44)
            .background(color, in: .rect(cornerRadius: Theme.Radius.tile))
    }

    private var arrow: some View {
        Image(systemName: "arrow.down")
            .font(.callout.weight(.bold))
            .foregroundStyle(Theme.muted)
    }
}
