import SwiftUI

/// One day on the runway: a faint cell, filled from the bottom with what the day cost.
struct RunwayColumn: View {
    let day: RunwayDay
    let height: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: Theme.Radius.cell)
            .fill(day.phase == .future ? Theme.track.opacity(0.5) : Theme.track)
            .overlay(alignment: .bottom) {
                RoundedRectangle(cornerRadius: Theme.Radius.cell)
                    .fill(day.isOver ? Theme.over : Theme.accent)
                    .frame(height: height * day.fill)
            }
            .overlay {
                if day.phase == .today {
                    RoundedRectangle(cornerRadius: Theme.Radius.cell)
                        .stroke(Theme.ink, lineWidth: Theme.Stroke.today)
                }
            }
            .frame(maxWidth: .infinity)
    }
}
