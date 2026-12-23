import SwiftUI

/// The habit curve: axes, a line that draws itself once through four milestones (7, 21, 66 and
/// 67+ days, the last sealed green), dashed guides to each, and the four stages under the axis.
struct GraphStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn: CGFloat = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            StepText(title: OnboardingConfig.graphTitle)
                .padding(.top, Theme.Spacing.lg)
            chart
                .padding(.horizontal, Theme.Spacing.xl)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("A curve rising over 7, 21, 66 and 67 or more days: trigger, resistance, stabilization, automaticity.")
            Spacer(minLength: 0)
            Text(OnboardingConfig.graphMessage)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Theme.Spacing.xl)
                .padding(.bottom, Theme.Spacing.md)
        }
        .onAppear {
            withAnimation(reduceMotion ? nil : Motion.draw) { drawn = 1 }
        }
    }

    private var chart: some View {
        VStack(spacing: Theme.Spacing.xs) {
            GeometryReader { proxy in
                let size = proxy.size
                let milestones = Array(HabitCurve.points.dropFirst())
                ZStack(alignment: .topLeading) {
                    // Dashed guides from each milestone to both axes.
                    Path { path in
                        for point in milestones {
                            let at = CGPoint(x: point.x * size.width, y: point.y * size.height)
                            path.move(to: CGPoint(x: 0, y: at.y)); path.addLine(to: at)
                            path.move(to: at); path.addLine(to: CGPoint(x: at.x, y: size.height))
                        }
                    }
                    .stroke(Theme.muted.opacity(0.5), style: StrokeStyle(lineWidth: Theme.Line.hairline, dash: Theme.Line.dash))
                    .opacity(drawn)

                    HabitCurve()
                        .fill(LinearGradient(colors: [Theme.accentSoft, Theme.accentTint.opacity(0)], startPoint: .top, endPoint: .bottom))
                        .opacity(drawn)
                    HabitCurve(closed: false)
                        .trim(from: 0, to: drawn)
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Line.selection * 2, lineCap: .round))

                    // Axes.
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 0)); path.addLine(to: CGPoint(x: 0, y: size.height))
                        path.addLine(to: CGPoint(x: size.width, y: size.height))
                    }
                    .stroke(Theme.secondary, style: StrokeStyle(lineWidth: Theme.Line.selection, lineCap: .round))

                    ForEach(milestones.indices, id: \.self) { index in
                        marker(index: index, last: index == milestones.count - 1)
                            .position(x: milestones[index].x * size.width, y: milestones[index].y * size.height)
                            .opacity(drawn)
                    }
                }
            }
            .frame(height: Theme.Size.graphHeight)
            .padding(.top, Theme.Spacing.xl)
            // Room on the right for the last seal and its label, which sit on the plot's edge.
            .padding(.trailing, Theme.Spacing.lg)

            HStack(spacing: 0) {
                ForEach(OnboardingConfig.graphStages, id: \.self) { stage in
                    Text(stage)
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.trailing, Theme.Spacing.lg)
        }
    }

    /// A ring on the line (a green seal for the last) with its day count above it.
    private func marker(index: Int, last: Bool) -> some View {
        let gap = Theme.Spacing.xxs
        return ZStack {
            if last {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: Theme.Size.checkBadge + Theme.Spacing.xxs))
                    .foregroundStyle(Theme.success)
                    .background(Circle().fill(Theme.surface).padding(Theme.Spacing.xxs))
            } else {
                Circle()
                    .fill(Theme.surface)
                    .overlay(Circle().stroke(Theme.accent, lineWidth: Theme.Line.selection * 1.5))
                    .frame(width: Theme.Size.graphDot, height: Theme.Size.graphDot)
            }
        }
        .overlay(alignment: last ? .topTrailing : .top) {
            Text(OnboardingConfig.graphDays[index])
                .font(Theme.Typeface.captionStrong)
                .foregroundStyle(Theme.ink)
                .fixedSize()
                // The label's bottom sits a little above the marker's top, never on it.
                .alignmentGuide(.top) { $0[.bottom] + gap }
                // The last label ends at the marker, so it stays inside the plot's right edge.
                .alignmentGuide(.trailing) { $0[.trailing] }
        }
    }
}
