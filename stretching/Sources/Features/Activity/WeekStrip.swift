import SwiftUI

/// This week, day by day: a stripe in the colour of the class on each day you stretched.
struct WeekStrip: View {
    let sessions: [ClassSession]
    @Environment(\.now) private var now

    private var days: [Date] {
        let calendar = Calendar.current
        guard let start = calendar.dateInterval(of: .weekOfYear, for: now)?.start else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    /// The yarn of each day's last class.
    private var threads: [Date: Color] {
        var result: [Date: Color] = [:]
        for session in sessions.sorted(by: { $0.startedAt < $1.startedAt }) {
            result[Calendar.current.startOfDay(for: session.startedAt)] = Catalog.stretchClass(session.classID)?.category.thread ?? Theme.accent
        }
        return result
    }

    var body: some View {
        let threads = threads
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(days, id: \.self) { day in
                let thread = threads[Calendar.current.startOfDay(for: day)]
                let isToday = Calendar.current.isDate(day, inSameDayAs: now)
                VStack(spacing: Theme.Spacing.xs) {
                    WovenMat(stripes: [MatStripe(color: thread ?? Theme.well, weight: 1)], fringe: 0)
                        .frame(height: 40)
                        .clipShape(.rect(cornerRadius: 8))
                        .opacity(day > now ? 0.5 : 1)
                    Text(day.formatted(.dateTime.weekday(.narrow)))
                        .font(Theme.Typeface.caption.weight(isToday ? .bold : .regular))
                        .foregroundStyle(isToday ? Theme.accent : Theme.secondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide)))\(thread != nil ? ", stretched" : "")")
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .card(padding: Theme.Spacing.sm)
    }
}
