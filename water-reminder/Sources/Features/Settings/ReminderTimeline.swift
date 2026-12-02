import SwiftUI

/// The reminder times drawn across the waking day (the earliest first reminder to the latest last
/// one): a thin line for the day, a thicker stretch from the first reminder to the last, a bead at
/// every reminder, and the first and last reminder times printed under their beads (the last one
/// can fall before the window's end, e.g. 20:00 every 3 hours from 8:00). Deep water while
/// reminders are on, muted while they are off, so changing a time moves the stretch you see.
/// VoiceOver skips it: the switch under it says the count and the times.
struct ReminderTimeline: View {
    let schedule: ReminderSchedule
    let isOn: Bool

    private var firstMinute: Double { Double((ReminderConfig.startHours.first ?? 0) * 60) }
    private var lastMinute: Double { Double((ReminderConfig.endHours.last ?? 24) * 60) }

    var body: some View {
        let firstMinute = firstMinute
        let span = max(1, lastMinute - firstMinute)
        let isOn = isOn
        let slots = schedule.slots.map { Double(($0.hour ?? 0) * 60 + ($0.minute ?? 0)) }
        Canvas { context, size in
            let dot = Theme.Size.timelineDot
            let y = Theme.Size.timelineLineY
            func x(_ minutes: Double) -> CGFloat {
                dot / 2 + CGFloat((minutes - firstMinute) / span) * (size.width - dot)
            }
            let ink = isOn ? Theme.accent : Theme.muted

            var day = Path()
            day.move(to: CGPoint(x: dot / 2, y: y))
            day.addLine(to: CGPoint(x: size.width - dot / 2, y: y))
            context.stroke(day, with: .color(Theme.hairline), style: StrokeStyle(lineWidth: Theme.Stroke.dayLine, lineCap: .round))

            guard let first = slots.first, let last = slots.last else { return }
            var window = Path()
            window.move(to: CGPoint(x: x(first), y: y))
            window.addLine(to: CGPoint(x: x(last), y: y))
            context.stroke(window, with: .color(ink), style: StrokeStyle(lineWidth: Theme.Stroke.windowLine, lineCap: .round))

            for minutes in slots {
                let bead = Path(ellipseIn: CGRect(x: x(minutes) - dot / 2, y: y - dot / 2, width: dot, height: dot))
                context.fill(bead, with: .color(Theme.background))
                context.stroke(bead, with: .color(ink), lineWidth: Theme.Stroke.selected)
            }

            let top = y + dot / 2 + Theme.Spacing.xs
            let texts = (first == last ? [first] : [first, last]).map { minutes in
                let text = context.resolve(
                    Text(Self.time(minutes))
                        .font(Theme.Typeface.scale)
                        .monospacedDigit()
                        .foregroundStyle(Theme.secondary)
                )
                return (text: text, width: text.measure(in: size).width, x: x(minutes))
            }
            // Each time sits centred under its bead; when the two would touch they part evenly
            // around the middle, and neither leaves the row.
            var centers = texts.map(\.x)
            if texts.count == 2 {
                let gap = Theme.Spacing.xs
                let overlap = (texts[0].x + texts[0].width / 2 + gap) - (texts[1].x - texts[1].width / 2)
                if overlap > 0 {
                    centers[0] -= overlap / 2
                    centers[1] += overlap / 2
                }
            }
            for (index, item) in texts.enumerated() {
                let center = min(size.width - item.width / 2, max(item.width / 2, centers[index]))
                context.draw(item.text, at: CGPoint(x: center, y: top), anchor: .top)
            }
        }
        .frame(height: Theme.Size.timelineHeight)
        .accessibilityHidden(true)
    }

    /// "8:00" or "8:00 AM" for minutes after midnight, in the phone's own clock style.
    private static func time(_ minutes: Double) -> String {
        let total = Int(minutes)
        let date = Calendar.current.date(bySettingHour: total / 60, minute: total % 60, second: 0, of: .now) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }
}
