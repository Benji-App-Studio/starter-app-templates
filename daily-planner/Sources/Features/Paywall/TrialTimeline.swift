import SwiftUI

/// "How your free trial works": today, the reminder, the day it starts.
struct TrialTimeline: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("How your free trial works")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            ForEach(Array(PaywallConfig.trialSteps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: Theme.Spacing.md) {
                    VStack(spacing: 0) {
                        Image(systemName: step.symbol)
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(Theme.onAccent)
                            .frame(width: 32, height: 32)
                            .background(.tint, in: .circle)
                        if index < PaywallConfig.trialSteps.count - 1 {
                            Rectangle().fill(.tint.opacity(0.3)).frame(width: 3, height: 24)
                        }
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(step.title).font(Theme.Typeface.subheadline.weight(.semibold)).foregroundStyle(Theme.ink)
                        Text(step.text).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                    }
                }
                .accessibilityElement(children: .combine)
                .opacity(shown ? 1 : 0)
                .offset(y: shown || reduceMotion ? 0 : 8)
                .animation(Motion.step.delay(0.08 * Double(index)), value: shown)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .onAppear { shown = true }
    }
}
