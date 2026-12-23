import SwiftUI

/// The big ring: today's steps against the goal. Past 100% a second lap in mint shows the extra.
struct StepRing: View {
    let steps: Int
    let goal: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown: Double = 0

    private var progress: Double { goal > 0 ? Double(steps) / Double(goal) : 0 }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.track, lineWidth: Theme.Size.ringLine)
            Circle()
                .trim(from: 0, to: min(1, shown))
                .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Size.ringLine, lineCap: .round))
                .rotationEffect(.degrees(-90))
            if shown > 1 {
                Circle()
                    .trim(from: 0, to: min(1, shown - 1))
                    .stroke(Theme.mint, style: StrokeStyle(lineWidth: Theme.Size.ringLine, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            VStack(spacing: Theme.Spacing.xxs) {
                Text("Today")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
                Text(steps.formatted())
                    .font(Theme.Typeface.hero)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText(value: Double(steps)))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text("of \(goal.formatted()) steps")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(.horizontal, Theme.Size.ringLine + Theme.Spacing.md)
            .dynamicTypeSize(...Theme.TypeCap.ring)
        }
        .frame(width: Theme.Size.ring, height: Theme.Size.ring)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Today, \(steps.formatted()) of \(goal.formatted()) steps")
        .accessibilityValue("\(Int(progress * 100)) percent")
        .onAppear { fill() }
        .onChange(of: progress) { fill() }
        .animation(Motion.gated(Motion.step, reduceMotion: reduceMotion), value: steps)
    }

    private func fill() {
        withAnimation(Motion.gated(Motion.fill, reduceMotion: reduceMotion)) {
            shown = min(2, progress)
        }
    }
}
