import SwiftUI

/// The smoke-free counter in the sky: the largest unit as one big number, the rest on a line under it.
/// Before the quit day, the countdown or a button to choose the day.
struct CounterView: View {
    @Environment(Router.self) private var router
    let math: QuitMath

    var body: some View {
        if math.hasQuit {
            NavigationLink(value: DashboardRoute.metric(.smokeFree)) {
                counter(elapsed: math.elapsed)
            }
            .buttonStyle(PressStyle())
        } else {
            VStack(spacing: Theme.Spacing.sm) {
                Text(math.timeUntilQuit == nil ? "Your quit day" : "Your quit day is in")
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.secondary)
                if let left = math.timeUntilQuit {
                    figure(left)
                    QuietButton(title: "Change my quit date", action: openDate)
                        .fixedSize()
                        .padding(.horizontal, Theme.Spacing.md)
                        .background(Theme.onSky, in: .capsule)
                } else {
                    Text("Pick a day when you're ready")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                    PrimaryButton(title: "Set my quit date", isCompact: true, action: openDate)
                }
            }
            .multilineTextAlignment(.center)
            // The words stand on the drawn sky, like the figure.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    private func counter(elapsed: TimeInterval) -> some View {
        VStack(spacing: 0) {
            Text(Metric.smokeFree.title)
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(Theme.secondary)
            figure(elapsed)
        }
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Metric.smokeFree.title)
        .accessibilityValue(Duration.seconds(Int(elapsed) / 60 * 60).formatted(.units(allowed: [.days, .hours, .minutes], width: .wide)))
    }

    private func figure(_ interval: TimeInterval) -> some View {
        let clock = ClockFigure(interval)
        return VStack(spacing: Theme.Spacing.xxs) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Text("\(clock.lead)")
                    .font(Theme.Typeface.hero)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(clock.lead)))
                Text(clock.leadUnit)
                    .font(Theme.Typeface.title)
            }
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(Theme.Scale.hero)
            Text(clock.rest)
                .font(Theme.Typeface.labelStrong)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs - 2)
                .background(Theme.onSky, in: .capsule)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .animation(Motion.quick, value: Int(interval))
    }

    private func openDate() {
        router.open(.quitDate)
    }
}
