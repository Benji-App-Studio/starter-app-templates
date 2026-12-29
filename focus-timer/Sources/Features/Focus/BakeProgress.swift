import SwiftUI

/// How far the batch is: a bar in ink with a cookie riding its tip, and the cookies baked so far.
struct BakeProgress: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let session: TimerSession

    var body: some View {
        TimelineView(.periodic(from: session.startedAt, by: 1)) { context in
            let share = session.progress(at: context.date)
            let cookies = Economy.reward(minutes: session.minutesBaked(at: context.date), pro: model.entitled).cookies
            let batch = Economy.reward(minutes: session.minutes, pro: model.entitled).cookies
            VStack(spacing: Theme.Spacing.xxs) {
                CookieBar(share: share)
                    .animation(reduceMotion ? nil : .linear(duration: 1), value: share)
                Text(session.isOvertime ? "\(cookies) COOKIES AND COUNTING" : "\(cookies) OF \(batch) COOKIES BAKED")
                    .font(Theme.Typeface.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.onColor)
                    .contentTransition(.numericText(value: Double(cookies)))
                    .animation(Motion.quick, value: cookies)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
