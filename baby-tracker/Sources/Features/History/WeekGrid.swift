import SwiftUI

/// Day columns of 24 hours, edge to edge, with a colored bar for every entry so patterns across the week
/// stand out. Night hours sit on a shaded band; dashed lines mark every three hours.
struct WeekGrid: View {
    /// The hour-label gutter; the week strip above indents its days by the same width so columns line up.
    static let labelWidth: CGFloat = 44

    let days: [Date]
    let entries: [LogEntry]
    var showsDayHeader = false
    let open: (LogEntry) -> Void
    @Environment(AppModel.self) private var model
    @State private var grown = false

    private let height: CGFloat = 576

    var body: some View {
        VStack(spacing: 0) {
            if showsDayHeader { dayHeader }
            HStack(alignment: .top, spacing: 0) {
                labels
                ZStack(alignment: .top) {
                    shading
                    lines
                    HStack(spacing: 0) {
                        ForEach(days, id: \.self) { column($0) }
                    }
                }
            }
            .frame(height: height)
            .padding(.vertical, Theme.Spacing.md)
            .background(Theme.raised.opacity(0.5))
        }
        .onAppear { withAnimation(Motion.fill) { grown = true } }
    }

    private func y(_ minutes: Int) -> CGFloat { CGFloat(minutes) / 1440 * height }

    private var dayHeader: some View {
        HStack(spacing: 0) {
            Color.clear.frame(width: Self.labelWidth)
            ForEach(days, id: \.self) { day in
                let isToday = Calendar.current.isDateInToday(day)
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(day.formatted(.dateTime.weekday(.short)))
                        .font(Theme.Typeface.micro.weight(.semibold))
                    Text(day.formatted(.dateTime.day()))
                        .font(Theme.Typeface.callout.monospacedDigit())
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(isToday ? Theme.onAccent : Theme.ink)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(isToday ? Theme.accent : .clear)
                .accessibilityElement(children: .combine)
            }
        }
        .background(Theme.surface)
    }

    private var labels: some View {
        ZStack(alignment: .top) {
            ForEach(Array(stride(from: 0, through: 24, by: 3)), id: \.self) { hour in
                Text(label(hour))
                    .font(Theme.Typeface.micro.monospacedDigit())
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(-2)
                    .fixedSize()
                    .alignmentGuide(.top) { $0[VerticalAlignment.center] }
                    .offset(y: y(hour * 60))
            }
        }
        .frame(width: Self.labelWidth, height: height, alignment: .top)
        .accessibilityHidden(true)
    }

    /// Daytime (the hours set in Account) is light; the night around it stays shaded.
    private var shading: some View {
        let start = model.dayStartMinutes, end = model.dayEndMinutes
        return ZStack(alignment: .top) {
            if end > start {
                Rectangle().fill(Theme.surface)
                    .frame(height: y(end - start))
                    .offset(y: y(start))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var lines: some View {
        Canvas { context, size in
            for hour in stride(from: 3, to: 24, by: 3) {
                let lineY = CGFloat(hour) / 24 * size.height
                var path = Path()
                path.move(to: CGPoint(x: 0, y: lineY))
                path.addLine(to: CGPoint(x: size.width, y: lineY))
                context.stroke(path, with: .color(Theme.hairline), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            }
        }
        .accessibilityHidden(true)
    }

    private func column(_ day: Date) -> some View {
        let start = Calendar.current.startOfDay(for: day)
        let end = start.addingTimeInterval(86_400)
        let list = entries.filter { entry in
            let finish = entry.isRunning ? Date.now : (entry.end ?? entry.start)
            return entry.start < end && finish >= start
        }
        return ZStack(alignment: .top) {
            Color.clear
            ForEach(list) { entry in
                let from = max(entry.start, start)
                let finish = entry.isRunning ? Date.now : (entry.end ?? entry.start.addingTimeInterval(max(entry.duration(), 900)))
                let to = min(max(finish, from.addingTimeInterval(900)), end)
                let top = from.timeIntervalSince(start) / 86_400 * height
                let barHeight = max(5, to.timeIntervalSince(from) / 86_400 * height)
                Button { open(entry) } label: {
                    Rectangle()
                        .fill(entry.kind.seriesColor)
                        .frame(height: grown ? barHeight : 0)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 2)
                .offset(y: top)
                .accessibilityLabel("\(EntrySummary.title(entry)), \(Format.dayTime(entry.start))")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// "12 AM", "3", "6 AM" … on two lines at the quarter days, a bare hour in between.
    private func label(_ hour: Int) -> String {
        let date = Calendar.current.date(bySettingHour: hour % 24, minute: 0, second: 0, of: .now) ?? .now
        if hour % 6 == 0 {
            return date.formatted(.dateTime.hour()).replacingOccurrences(of: " ", with: "\n").replacingOccurrences(of: "\u{202F}", with: "\n")
        }
        return date.formatted(.dateTime.hour(.defaultDigits(amPM: .omitted)))
    }
}
