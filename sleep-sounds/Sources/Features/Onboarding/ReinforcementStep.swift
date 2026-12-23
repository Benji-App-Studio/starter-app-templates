import SwiftUI

/// "Don't worry! We're here to help": a curve that draws itself over a faint grid from day 1 to
/// day 7, ending at a white dot tagged "Your sleep in 7 days".
struct ReinforcementStep: View {
    let step: OnboardingStep
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn: CGFloat = 0

    private let chartHeight: CGFloat = 180

    var body: some View {
        VStack(spacing: Theme.Spacing.section) {
            Text(step.title)
                .font(Theme.Typeface.hero)
                .foregroundStyle(Theme.onSky)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: Theme.Spacing.md) {
                chart
                HStack {
                    Text("Day 1")
                    Spacer()
                    Text("Day 3")
                    Spacer()
                    Text("Day 7")
                }
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(Theme.onSky)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            // A fixed-height drawing: its labels stop growing so the tag never covers the curve.
            // VoiceOver reads the whole chart as one label.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("A chart of sleep rising from day 1 to day 7")
            .padding(.top, Theme.Spacing.md)
            Text(LocalizedStringKey(step.body))
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.onSky)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Theme.Spacing.md)
        }
        .padding(.top, Theme.Spacing.lg)
        .onAppear {
            withAnimation(Motion.animation(Motion.build, reduceMotion: reduceMotion)) { drawn = 1 }
        }
    }

    private var chart: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let start = CGPoint(x: size.width * SleepCurve.start.x, y: size.height * SleepCurve.start.y)
            let end = CGPoint(x: size.width * SleepCurve.end.x, y: size.height * SleepCurve.end.y)
            ZStack {
                // Four faint grid lines across the chart.
                ForEach(1..<5) { row in
                    Rectangle()
                        .fill(Theme.onSky.opacity(0.1))
                        .frame(height: Theme.Stroke.hairline)
                        .position(x: size.width / 2, y: size.height * CGFloat(row) / 5)
                }
                SleepCurve()
                    .trim(from: 0, to: drawn)
                    .stroke(
                        LinearGradient(colors: [Theme.curveStart, Theme.curveEnd], startPoint: .leading, endPoint: .trailing),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                Circle()
                    .fill(Theme.curveStart)
                    .frame(width: 12, height: 12)
                    .position(start)
                Group {
                    Path { path in
                        path.move(to: CGPoint(x: end.x - 40, y: end.y))
                        path.addLine(to: CGPoint(x: end.x - 10, y: end.y))
                    }
                    .stroke(Theme.onSky, style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
                    Circle()
                        .fill(Theme.onSky)
                        .frame(width: 16, height: 16)
                        .shadow(color: Theme.curveEnd, radius: 6)
                        .position(end)
                    Text("Your sleep in 7 days")
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.skyTop)
                        .fixedSize()
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xs)
                        .background(Theme.onSky, in: .rect(cornerRadius: 8))
                        .position(x: end.x - 40 - 70, y: end.y)
                }
                .opacity(drawn >= 1 ? 1 : 0)
                .animation(Motion.step, value: drawn)
            }
        }
        .frame(height: chartHeight)
    }
}
