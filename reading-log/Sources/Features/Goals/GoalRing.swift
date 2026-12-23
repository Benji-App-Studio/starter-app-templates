import SwiftUI

/// The big ring on the Goals tab: progress over target, in the goal's unit.
struct GoalRing: View {
    let progress: Int
    let target: Int
    let unit: String
    let isMet: Bool

    var body: some View {
        ZStack {
            ProgressRing(progress: Double(progress) / Double(max(target, 1)), tint: isMet ? Theme.forest : Theme.accent)
            VStack(spacing: Theme.Spacing.xxs) {
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    Text("\(progress)")
                        .foregroundStyle(isMet ? Theme.forest : Theme.accent)
                        .contentTransition(.numericText())
                    Text("/\(target)").foregroundStyle(Theme.ink)
                }
                .font(Theme.Typeface.bigNumber)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                Text(unit)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
            .padding(Theme.Spacing.xl)
            .animation(Motion.value, value: progress)
        }
        .frame(width: Theme.Size.ring, height: Theme.Size.ring)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(progress) of \(target) \(unit)")
        .sensoryFeedback(.success, trigger: isMet) { _, new in new }
    }
}
