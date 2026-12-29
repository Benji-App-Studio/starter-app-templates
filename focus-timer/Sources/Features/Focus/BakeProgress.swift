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
                bar(share)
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

    private func bar(_ share: Double) -> some View {
        let size = Theme.Size.bakeBar
        let tip = size.height + (size.width - size.height) * share
        return Capsule()
            .fill(Theme.nightVeil)
            .overlay(alignment: .leading) {
                Capsule().fill(Theme.honey).frame(width: tip)
            }
            .overlay(Capsule().strokeBorder(Theme.nightLine, lineWidth: Theme.Stroke.thin))
            .frame(width: size.width, height: size.height)
            .overlay(alignment: .leading) {
                Image(decorative: Currency.cookies.icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.bakeCookie, height: Theme.Size.bakeCookie)
                    .offset(x: tip - size.height / 2 - Theme.Size.bakeCookie / 2)
            }
            .frame(height: Theme.Size.bakeCookie)
    }
}
