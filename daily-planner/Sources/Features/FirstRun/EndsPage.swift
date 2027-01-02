import SwiftUI

/// The two ends of the line: the sun and the moon, each with its time.
struct EndsPage: View {
    @Binding var wake: Int
    @Binding var bed: Int

    var body: some View {
        RunPage(title: "Where do we tie the rope?", text: "One end where you get up, one end where you go to bed.") {
            VStack(spacing: 0) {
                end("I get up", "deco-sun", time: Binding(get: { TimeText.date(wake) }, set: { date in
                    wake = PlanDay.minuteOfDay(date)
                    bed = DayEnds.bedMinute(bed % 1440, wake: wake)
                }), at: wake)
                Canvas { context, size in
                    var rope = Path()
                    rope.move(to: CGPoint(x: size.width / 2, y: 0))
                    rope.addLine(to: CGPoint(x: size.width / 2, y: size.height))
                    context.rope(rope)
                }
                .frame(height: 64)
                .overlay {
                    Text("\(DurationText.long(bed - wake)) of line")
                        .font(Theme.Typeface.headline.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, 6)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.chip))
                        .contentTransition(.numericText())
                }
                end("I go to bed", "deco-moon", time: Binding(get: { TimeText.date(bed) }, set: { date in
                    bed = DayEnds.bedMinute(PlanDay.minuteOfDay(date), wake: wake)
                }), at: bed)
            }
            .animation(Motion.quick, value: bed - wake)
        }
    }

    private func end(_ title: String, _ art: String, time: Binding<Date>, at minute: Int) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(decorative: art).resizable().scaledToFit().frame(width: 64, height: 64)
            ViewThatFits(in: .horizontal) {
                HStack {
                    Text(title).fixedSize()
                    Spacer(minLength: Theme.Spacing.xs)
                    picker(title, time)
                }
                VStack(alignment: .leading) {
                    Text(title)
                    picker(title, time)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(Theme.Typeface.title3)
            .foregroundStyle(Theme.ink)
        }
        .card()
    }

    private func picker(_ title: String, _ time: Binding<Date>) -> some View {
        DatePicker(title, selection: time, displayedComponents: .hourAndMinute).labelsHidden()
    }
}
