import SwiftUI

/// The plan's ring as a 24-hour dial with midnight at twelve o'clock: the fasting window is the
/// dawn arc from the usual start time, the plan's ratio and name sit in the middle.
struct PlanDialRing: View {
    let plan: FastingProtocol
    let startHour: Int
    let startMinute: Int

    var body: some View {
        FastingRing(
            tickCount: 24,
            arcStart: Double(startHour * 60 + startMinute) / (24 * 60),
            arcLength: Double(plan.fastHours) / 24,
            markerPosition: nil,
            stroke: Theme.Ring.compactStroke
        ) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(plan.id)
                    .font(Theme.Typeface.fact)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.opacity)
                Text(plan.name)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .animation(Motion.step, value: plan)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        .frame(width: Theme.Size.planDial, height: Theme.Size.planDial)
    }
}
