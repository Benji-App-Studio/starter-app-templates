import SwiftUI

/// Day columns of 24 hours on one card, with a coloured bar for every entry, so patterns across the week
/// stand out. Night lies on a shaded band; dashed lines mark every three hours.
struct WeekGrid: View {
    /// The column of hour labels; the week strip above indents its days by the same width.
    static let labelWidth: CGFloat = 40
    private static let height: CGFloat = 576

    let days: [Date]
    let entries: [LogEntry]
    var showsDayHeader = false
    let open: (LogEntry) -> Void
    @Environment(AppModel.self) private var model
    @State private var grown = false

    var body: some View {
        VStack(spacing: 0) {
            if showsDayHeader { dayHeader }
            HStack(alignment: .top, spacing: 0) {
                labels
                ZStack(alignment: .top) {
                    daylight
                    lines
                    HStack(spacing: 0) {
                        ForEach(days, id: \.self) { column($0) }
                    }
                }
                .clipShape(.rect(cornerRadius: Theme.Radius.control))
            }
            .frame(height: Self.height)
            .padding(.vertical, Theme.Spacing.md)
            .padding(.trailing, Theme.Spacing.xs)
        }
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .dynamicTypeSize(...Theme.Typeface.limit)
        .onAppear { withAnimation(Motion.fill) { grown = true } }
    }

    private var dayHeader: some View {
        HStack(spacing: 0) {
            Color.clear.frame(width: Self.labelWidth, height: 1)
            ForEach(days, id: \.self) { day in
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(day.formatted(.dateTime.weekday(.narrow)))
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(Theme.secondary)
                    Text(day.formatted(.dateTime.day()))
                        .font(Theme.Typeface.callout.weight(day == model.today ? .bold : .regular).monospacedDigit())
                        .foregroundStyle(day == model.today ? Theme.accent : Theme.ink)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.top, Theme.Spacing.md)
        .padding(.trailing, Theme.Spacing.xs)
    }

    private var labels: some View {
        ZStack(alignment: .top) {
            ForEach(Array(stride(from: 0, through: 24, by: 3)), id: \.self) { hour in
                Text(label(hour))
                    .font(Theme.Typeface.micro.monospacedDigit())
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize()
                    .alignmentGuide(.top) { $0[VerticalAlignment.center] }
                    .offset(y: y(hour * 60))
            }
        }
        .frame(width: Self.labelWidth, height: Self.height, alignment: .top)
        .accessibilityHidden(true)
    }

    /// The daytime hours the parent set are light; the night around them stays shaded.
    private var daylight: some View {
        let start = model.dayStartMinutes, end = max(model.dayEndMinutes, model.dayStartMinutes)
        return ZStack(alignment: .top) {
            Theme.raised.opacity(0.6)
            Theme.surface.frame(height: y(end - start)).offset(y: y(start))
        }
    }

    private var lines: some View {
        Canvas { context, size in
            for hour in stride(from: 3, to: 24, by: 3) {
                let line = CGFloat(hour) / 24 * size.height
                let path = Path { path in
                    path.move(to: CGPoint(x: 0, y: line))
                    path.addLine(to: CGPoint(x: size.width, y: line))
                }
                context.stroke(path, with: .color(Theme.hairline), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            }
        }
        .accessibilityHidden(true)
    }

    private func column(_ day: Date) -> some View {
        GeometryReader { proxy in
            ForEach(GridSlot.slots(on: day, entries)) { slot in
                let width = (proxy.size.width - 4) / CGFloat(slot.lanes)
                let height = max(5, (slot.bottom - slot.top) * Self.height)
                Button { open(slot.entry) } label: {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(slot.entry.kind.seriesColor)
                        .frame(width: max(2, width - 1), height: grown ? height : 0)
                        .frame(height: height, alignment: .top)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .offset(x: 2 + width * CGFloat(slot.lane), y: slot.top * Self.height)
                .accessibilityLabel("\(EntrySummary.title(slot.entry)), \(Format.dayTime(slot.entry.start))")
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func y(_ minutes: Int) -> CGFloat { CGFloat(minutes) / 1440 * Self.height }

    /// "12 AM" on two lines at the quarter days, a bare hour in between.
    private func label(_ hour: Int) -> String {
        let date = Calendar.current.date(bySettingHour: hour % 24, minute: 0, second: 0, of: .now) ?? .now
        guard hour % 6 == 0 else { return date.formatted(.dateTime.hour(.defaultDigits(amPM: .omitted))) }
        return date.formatted(.dateTime.hour()).components(separatedBy: .whitespaces).joined(separator: "\n")
    }
}
