import SwiftUI

/// Minutes listened on each of the last seven nights, with the goal as a dashed line.
struct WeekBars: View {
    let bars: [NightBar]
    let goalMinutes: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// False until the card first scrolls into view, so the bars grow up from the baseline once.
    @State private var grown = false

    private var ceiling: Double {
        Double(max(goalMinutes, bars.map(\.minutes).max() ?? 0))
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
            ForEach(bars) { bar in
                VStack(spacing: Theme.Spacing.xxs) {
                    Capsule()
                        .fill(bar.isTonight ? Theme.accent : Theme.accent.opacity(0.45))
                        .frame(height: max(4, Theme.Size.weekBar * Double(bar.minutes) / max(1, ceiling)))
                        .scaleEffect(x: 1, y: grown || reduceMotion ? 1 : 0, anchor: .bottom)
                        .frame(height: Theme.Size.weekBar, alignment: .bottom)
                    Text(bar.night, format: .dateTime.weekday(.narrow))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(bar.isTonight ? Theme.ink : Theme.muted)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(bar.night.formatted(.dateTime.weekday(.wide)))
                .accessibilityValue(bar.minutes == 0 ? "No sound" : NightFormat.duration(Double(bar.minutes) * 60))
            }
        }
        .overlay(alignment: .top) {
            GeometryReader { proxy in
                Path { path in
                    let y = Theme.Size.weekBar * (1 - Double(goalMinutes) / max(1, ceiling))
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: proxy.size.width, y: y))
                }
                .stroke(Theme.muted, style: StrokeStyle(lineWidth: 1, dash: Theme.Stroke.gridDash))
            }
            .frame(height: Theme.Size.weekBar)
            .accessibilityHidden(true)
        }
        // Grows when the card scrolls into view, not while it is still below the fold.
        .onScrollVisibilityChange(threshold: 0.6) { visible in
            guard visible, !grown else { return }
            withAnimation(Motion.animation(Motion.level, reduceMotion: reduceMotion)) { grown = true }
        }
    }
}
