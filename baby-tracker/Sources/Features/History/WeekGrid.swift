import SwiftUI

/// Seven columns of 24 hours with a colored bar for every entry, so patterns across the week stand out.
struct WeekGrid: View {
    let week: [Date]
    let entries: [LogEntry]
    let open: (LogEntry) -> Void
    @State private var grown = false

    private let height: CGFloat = 576

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top, spacing: Theme.Spacing.xxs) {
                VStack(spacing: 0) {
                    ForEach(Array(stride(from: 0, through: 24, by: 3)), id: \.self) { hour in
                        Text(label(hour))
                            .font(Theme.Typeface.micro.monospacedDigit())
                            .foregroundStyle(Theme.muted)
                            .frame(height: hour == 24 ? 12 : height / 8, alignment: .top)
                    }
                }
                .frame(width: 44)
                ForEach(week, id: \.self) { day in
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(day.formatted(.dateTime.weekday(.narrow)))
                            .font(Theme.Typeface.micro.weight(.semibold))
                            .foregroundStyle(Calendar.current.isDateInToday(day) ? Theme.accent : Theme.secondary)
                        column(day)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            legend
        }
        .padding(Theme.Spacing.md)
        .cardSurface()
        .onAppear { withAnimation(Motion.fill) { grown = true } }
    }

    private func column(_ day: Date) -> some View {
        let start = Calendar.current.startOfDay(for: day)
        let end = start.addingTimeInterval(86_400)
        let list = entries.filter { entry in
            let finish = entry.isRunning ? Date.now : (entry.end ?? entry.start)
            return entry.start < end && finish >= start
        }
        return ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 6).fill(Theme.raised.opacity(0.6))
            ForEach(list) { entry in
                let from = max(entry.start, start)
                let finish = entry.isRunning ? Date.now : (entry.end ?? entry.start.addingTimeInterval(max(entry.duration(), 900)))
                let to = min(max(finish, from.addingTimeInterval(900)), end)
                let y = from.timeIntervalSince(start) / 86_400 * height
                let h = max(4, to.timeIntervalSince(from) / 86_400 * height)
                Button { open(entry) } label: {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(entry.kind.barColor)
                        .frame(height: grown ? h : 0)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 3)
                .offset(y: y)
                .accessibilityLabel("\(EntrySummary.title(entry)) at \(Format.time(entry.start))")
            }
        }
        .frame(height: height)
    }

    private var legend: some View {
        let kinds = Array(Set(entries.map(\.kind))).sorted { $0.rawValue < $1.rawValue }
        return FlowLayout(spacing: Theme.Spacing.sm) {
            ForEach(kinds) { kind in
                HStack(spacing: Theme.Spacing.xxs) {
                    Circle().fill(kind.barColor).frame(width: 8, height: 8)
                    Text(kind.title).font(Theme.Typeface.micro).foregroundStyle(Theme.secondary)
                }
            }
        }
    }

    private func label(_ hour: Int) -> String {
        let date = Calendar.current.date(bySettingHour: hour % 24, minute: 0, second: 0, of: .now) ?? .now
        return date.formatted(.dateTime.hour())
    }
}
