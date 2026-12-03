import SwiftUI

/// One day: the watercolour day number, the weekday in script, the day's net, then its rows.
struct DayGroup: View {
    @Environment(AppModel.self) private var model
    let day: Date
    let entries: [Entry]
    let open: (Entry) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let dayNumber = Calendar.current.component(.day, from: day)
        let net = entries.reduce(0.0) { total, entry in
            switch entry.kind {
            case .income: total + entry.amount
            case .expense: total - entry.amount
            case .transfer: total
            }
        }
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack(spacing: Theme.Spacing.xs) {
                DayBadge(day: dayNumber, colorIndex: dayNumber)
                ScriptTitle(day.formatted(.dateTime.weekday(.wide)), font: Theme.Typeface.scriptSmall)
                Spacer()
                Text(model.money(net, signed: true))
                    .font(Theme.Typeface.footnote.monospacedDigit())
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
            .accessibilityAddTraits(.isHeader)
            ForEach(entries.sorted { $0.date > $1.date }) { entry in
                EntryRow(entry: entry) { open(entry) }
                    .transition(Motion.rowTransition(reduceMotion: reduceMotion))
                if entry.id != entries.last?.id { DashedRule().padding(.leading, Theme.Size.disc + Theme.Spacing.sm) }
            }
        }
    }
}
