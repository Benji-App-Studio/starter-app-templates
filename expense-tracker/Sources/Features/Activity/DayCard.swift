import SwiftUI

/// One day: its number on a drop of watercolour, the weekday, what went out, and the entries on a card.
struct DayCard: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let day: Date
    let entries: [Entry]
    /// Results of a search can be from any month, so they say which.
    var showsMonth = false

    var body: some View {
        let spent = entries.reduce(0.0) { $1.kind == .expense ? $0 + $1.amount : $0 }
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.xs) {
                DayBadge(day: Calendar.current.component(.day, from: day))
                GroupTitle(name)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: Theme.Spacing.xs)
                if spent > 0 {
                    Text(model.money(spent))
                        .font(Theme.Typeface.callout.monospacedDigit())
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
            .accessibilityValue(spent > 0 ? "Spent \(model.money(spent))" : "")
            .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                ForEach(entries) { entry in
                    VStack(spacing: 0) {
                        EntryRow(entry: entry) { model.entrySheet = .edit(entry) }
                        if entry.id != entries.last?.id { RowRule(inset: Theme.Size.disc + Theme.Spacing.sm) }
                    }
                    .transition(Motion.row(reduceMotion: reduceMotion))
                }
            }
            .rowsCard()
            .clipShape(.rect(cornerRadius: Theme.Radius.card, style: .continuous))
        }
    }

    private var name: String {
        let calendar = Calendar.current
        if showsMonth {
            return calendar.isDate(day, equalTo: model.today, toGranularity: .year)
                ? day.formatted(.dateTime.month(.wide)) : day.formatted(.dateTime.month(.wide).year())
        }
        if calendar.isDate(day, inSameDayAs: model.today) { return "Today" }
        if let before = calendar.date(byAdding: .day, value: -1, to: model.today), calendar.isDate(day, inSameDayAs: before) { return "Yesterday" }
        return day.formatted(.dateTime.weekday(.wide))
    }
}
