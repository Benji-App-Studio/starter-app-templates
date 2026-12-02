import SwiftUI

/// The week so far as seven dabs of paint: a written day in its mood, a missed day as a dashed
/// outline, the days still to come as faint patches, and an ink dot under today. It reads saved
/// days only, so a mood being tried on the dial never paints today early.
struct WeekStrip: View {
    let today: String
    /// Saved moods by day; days not in it are unwritten.
    let moods: [String: Mood]

    var body: some View {
        let days = DayKey.week(of: today)
        HStack(spacing: 0) {
            ForEach(days, id: \.self) { day in
                column(day)
                    .frame(maxWidth: .infinity)
            }
        }
        // The dabs keep one size so seven always fit across 320 pt; their labels stop growing before
        // they crowd (VoiceOver reads the whole week as one value).
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("This week")
        .accessibilityValue(summary(days))
    }

    private func column(_ day: String) -> some View {
        let mood = moods[day]
        let isFuture = day > today
        let isToday = day == today
        return VStack(spacing: Theme.Spacing.xxs) {
            Text(DayKey.weekdayInitial(day))
                .font(Theme.Typeface.caption.weight(isToday ? .semibold : .regular))
                .foregroundStyle(isToday ? Theme.ink : Theme.muted)
            DayDab(mood: mood, seed: DayKey.seed(day), isFuture: isFuture) {
                Text(DayKey.dayOfMonth(day), format: .number)
                    .font(Theme.Typeface.dayNumber)
                    .foregroundStyle(mood != nil ? Theme.ink : (isFuture ? Theme.muted : Theme.secondary))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .frame(width: Theme.Size.weekDab, height: Theme.Size.weekDab)
            Circle()
                .fill(Theme.ink)
                .frame(width: Theme.Size.todayDot, height: Theme.Size.todayDot)
                .opacity(isToday ? 1 : 0)
        }
    }

    /// "2 of 4 days so far written: Monday good, Wednesday great. Today is not written yet."
    private func summary(_ days: [String]) -> String {
        let sofar = days.filter { $0 <= today }
        let written = sofar.compactMap { day in
            moods[day].map { "\(DayKey.date(from: day).formatted(.dateTime.weekday(.wide))) \($0.label.lowercased())" }
        }
        var parts = ["\(written.count) of \(sofar.count) days so far written"]
        if !written.isEmpty { parts.append(written.formatted(.list(type: .and))) }
        parts.append(moods[today] == nil ? "Today is not written yet" : "Today is written")
        return parts.joined(separator: ". ")
    }
}
