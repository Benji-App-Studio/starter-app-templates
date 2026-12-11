import SwiftUI

/// The four trial steps joined by a line: set up (done, struck through), today, reminder, trial ends.
struct TrialTimeline: View {
    let steps: [TimelineStep]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                HStack(alignment: .top, spacing: Theme.Spacing.md) {
                    VStack(spacing: 0) {
                        node(step, isToday: index == 1)
                        if index < steps.count - 1 {
                            Rectangle()
                                .fill(index == 0 ? Theme.success : Theme.accent.opacity(0.35))
                                .frame(width: 3)
                                .frame(minHeight: Theme.Spacing.xl)
                        }
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(step.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(step.isDone ? Theme.muted : Theme.ink)
                            .strikethrough(step.isDone, color: Theme.muted)
                        Text(step.detail)
                            .font(Theme.Typeface.subheadline)
                            .foregroundStyle(Theme.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, Theme.Spacing.xs)
                    .padding(.bottom, Theme.Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .combine)
                .accessibilityValue(step.isDone ? "Done" : "")
                .opacity(isShown ? 1 : 0)
                .offset(y: isShown || reduceMotion ? 0 : Motion.rise)
                .animation(Motion.staggered(index + 1), value: isShown)
            }
        }
        .onAppear { isShown = true }
    }

    private func node(_ step: TimelineStep, isToday: Bool) -> some View {
        Image(systemName: step.symbol)
            .font(.subheadline.weight(.bold))
            .foregroundStyle(step.isDone || isToday ? Theme.onAccent : Theme.accent)
            .frame(width: 36, height: 36)
            .background(step.isDone ? Theme.success : (isToday ? Theme.accent : Theme.accentSoft), in: .circle)
            .accessibilityHidden(true)
    }
}
