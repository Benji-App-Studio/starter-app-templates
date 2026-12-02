import SwiftUI

/// A ring that fills toward the next milestone. The gold marker at the top is that milestone; it
/// fills in once the ring is complete (the onboarding plan step).
struct CounterRing<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let progress: Double
    var isComplete = false
    var lineWidth: CGFloat = Theme.Size.ringStroke
    var fillAnimation = Motion.fill
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.sunken, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(1, max(0, progress)))
                .stroke(Theme.accent, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(reduceMotion ? nil : fillAnimation, value: progress)
            content
        }
        .padding(lineWidth / 2)
        .overlay(alignment: .top) {
            Circle()
                .fill(isComplete ? Theme.gold : Theme.surface)
                .strokeBorder(Theme.gold, lineWidth: Theme.Stroke.node)
                .frame(width: lineWidth + Theme.Spacing.xxs, height: lineWidth + Theme.Spacing.xxs)
                .offset(y: -Theme.Spacing.xxs / 2)
                .animation(Motion.step, value: isComplete)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
