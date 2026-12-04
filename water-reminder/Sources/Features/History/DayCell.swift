import SwiftUI

/// One day in History's month: its number inside a ring that fills with the share of the goal.
struct DayCell: View {
    let number: Int
    let progress: Double
    let isToday: Bool
    let isSelected: Bool
    let isFuture: Bool

    var body: some View {
        let met = progress >= 1
        ZStack {
            Circle().stroke(Theme.silhouette, lineWidth: 3)
            Circle()
                .trim(from: 0, to: min(1, progress))
                .stroke(met ? Theme.mint : Theme.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
            if isSelected { Circle().fill(Theme.accentWash).padding(4) }
            Text("\(number)")
                .font(Theme.Typeface.subheadline.weight(isToday ? .heavy : .medium))
                .monospacedDigit()
                .foregroundStyle(isFuture ? Theme.muted : (isToday ? Theme.accentInk : Theme.ink))
        }
        .frame(width: Theme.Size.dayCell, height: Theme.Size.dayCell)
        .overlay(alignment: .topTrailing) {
            if met {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.mint)
                    .background(Theme.background, in: .circle)
                    .offset(x: 3, y: -3)
            }
        }
        .animation(Motion.quick, value: isSelected)
    }
}
