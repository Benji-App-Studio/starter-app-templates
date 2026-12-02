import SwiftUI

/// The printed rim: sixty minute ticks, every fifth one longer and darker. With `numerals` the
/// rim also prints 0, 5, 10 … 55 between the ticks and the face, like a real kitchen timer; the
/// ticks get shorter there so the numbers have room, and the face keeps its size.
struct DialTicks: View {
    var numerals = false

    var body: some View {
        Canvas { context, size in
            let diameter = min(size.width, size.height)
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let outer = diameter / 2 - diameter * Theme.Dial.rimInset
            let minutes = Theme.Dial.maxMinutes
            let majorLength = diameter * (numerals ? Theme.Dial.numeralMajorTick : Theme.Dial.majorTick)
            let minorLength = diameter * (numerals ? Theme.Dial.numeralMinorTick : Theme.Dial.minorTick)
            for index in 0..<minutes {
                let isMajor = index % 5 == 0
                let length = isMajor ? majorLength : minorLength
                let width = max(1, diameter * (isMajor ? Theme.Dial.majorTickWidth : Theme.Dial.minorTickWidth))
                let direction = Self.direction(index, of: minutes)
                var tick = Path()
                tick.move(to: CGPoint(x: center.x + direction.dx * (outer - length), y: center.y + direction.dy * (outer - length)))
                tick.addLine(to: CGPoint(x: center.x + direction.dx * outer, y: center.y + direction.dy * outer))
                context.stroke(
                    tick,
                    with: .color(isMajor ? Theme.ink : Theme.muted),
                    style: StrokeStyle(lineWidth: width, lineCap: .round)
                )
            }
            guard numerals else { return }
            let radius = diameter * Theme.Dial.numeralRadius
            let font = Font.custom(Theme.FontName.medium, fixedSize: max(Theme.Dial.numeralMinSize, diameter * Theme.Dial.numeralSize))
            for minute in stride(from: 0, to: minutes, by: Theme.Dial.numeralEvery) {
                let direction = Self.direction(minute, of: minutes)
                let numeral = context.resolve(Text("\(minute)").font(font).foregroundStyle(Theme.secondary))
                context.draw(
                    numeral,
                    at: CGPoint(x: center.x + direction.dx * radius, y: center.y + direction.dy * radius),
                    anchor: .center
                )
            }
        }
        .accessibilityHidden(true)
    }

    /// The unit vector from the centre to minute `index`, clockwise from 12 o'clock.
    private static func direction(_ index: Int, of minutes: Int) -> CGVector {
        let angle = Double(index) / Double(minutes) * 2 * .pi
        return CGVector(dx: sin(angle), dy: -cos(angle))
    }
}
