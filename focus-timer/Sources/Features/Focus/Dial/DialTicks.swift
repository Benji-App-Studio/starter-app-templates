import SwiftUI

/// The printed rim: sixty minute ticks, every fifth one longer and darker.
struct DialTicks: View {
    var body: some View {
        Canvas { context, size in
            let diameter = min(size.width, size.height)
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let outer = diameter / 2 - diameter * Theme.Dial.rimInset
            let minutes = Theme.Dial.maxMinutes
            for index in 0..<minutes {
                let isMajor = index % 5 == 0
                let length = diameter * (isMajor ? Theme.Dial.majorTick : Theme.Dial.minorTick)
                let width = max(1, diameter * (isMajor ? Theme.Dial.majorTickWidth : Theme.Dial.minorTickWidth))
                let angle = Double(index) / Double(minutes) * 2 * .pi
                let direction = CGVector(dx: sin(angle), dy: -cos(angle))
                var tick = Path()
                tick.move(to: CGPoint(x: center.x + direction.dx * (outer - length), y: center.y + direction.dy * (outer - length)))
                tick.addLine(to: CGPoint(x: center.x + direction.dx * outer, y: center.y + direction.dy * outer))
                context.stroke(
                    tick,
                    with: .color(isMajor ? Theme.ink : Theme.muted),
                    style: StrokeStyle(lineWidth: width, lineCap: .round)
                )
            }
        }
        .accessibilityHidden(true)
    }
}
