import SwiftUI

/// The running cycle as four coloured segments (period, follicular, fertile, luteal) with a dot
/// on today. Past the expected length, the bar stays full and the dot sits at the end.
struct PhaseBar: View {
    let math: CycleMath
    let day: Int

    private var segments: [(phase: CyclePhase, days: Int)] {
        let length = max(math.averageCycle, 1)
        let ovulation = length - CycleMath.lutealDays
        let period = min(math.averagePeriod, length)
        let fertileStart = max(ovulation - CycleMath.fertileBefore, period)
        let fertileEnd = min(ovulation + CycleMath.fertileAfter + 1, length)
        return [
            (.period, period),
            (.follicular, max(fertileStart - period, 0)),
            (.fertile, max(fertileEnd - fertileStart, 0)),
            (.luteal, max(length - fertileEnd, 0)),
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            GeometryReader { proxy in
                let total = CGFloat(max(math.averageCycle, 1))
                let unit = proxy.size.width / total
                ZStack(alignment: .leading) {
                    HStack(spacing: 2) {
                        ForEach(segments.filter { $0.days > 0 }, id: \.phase) { segment in
                            Capsule()
                                .fill(segment.phase.color)
                                .frame(width: max(unit * CGFloat(segment.days) - 2, 2))
                        }
                    }
                    Circle()
                        .fill(Theme.surface)
                        .overlay(Circle().stroke(Theme.ink, lineWidth: 2))
                        .frame(width: 16, height: 16)
                        .offset(x: min(unit * (CGFloat(day) - 0.5), proxy.size.width) - 8)
                }
            }
            .frame(height: 16)
            HStack {
                Text("Day 1")
                Spacer()
                Text("Day \(math.averageCycle)")
            }
            .font(Theme.Typeface.small)
            .foregroundStyle(Theme.muted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Day \(day) of about \(math.averageCycle)")
    }
}
