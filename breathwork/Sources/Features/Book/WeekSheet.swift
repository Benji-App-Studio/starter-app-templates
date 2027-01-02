import SwiftData
import SwiftUI

/// The sessions of one week, newest first.
struct WeekSheet: View {
    let week: BookWeek
    let title: String
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \BreathSession.date, order: .reverse) private var sessions: [BreathSession]

    var body: some View {
        let end = week.days.last.flatMap { Calendar.current.date(byAdding: .day, value: 1, to: $0) } ?? week.start
        let list = sessions.filter { $0.date >= week.start && $0.date < end }
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack {
                    Text(title).font(Theme.Typeface.title).accessibilityAddTraits(.isHeader)
                    Spacer()
                    SheetCloseButton { dismiss() }
                }
                LazyVStack(spacing: 0) {
                    ForEach(list) { session in
                        row(session)
                        if session.id != list.last?.id { Divider() }
                    }
                }
                .card(padding: Theme.Spacing.sm)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .foregroundStyle(Theme.ink)
        .presentationDetents([.medium, .large])
        .presentationBackground(Theme.page)
        .dynamicTypeSize(...Theme.pageTypeLimit)
    }

    private func row(_ session: BreathSession) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            PaperSwatch(paper: Catalog.category(of: session.sourceID).paper, folds: 3)
                .frame(width: 34, height: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(session.title).font(Theme.Typeface.headline)
                Text(session.date.formatted(.dateTime.weekday(.wide).hour().minute()))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: Theme.Spacing.xs)
            VStack(alignment: .trailing, spacing: 2) {
                Text(Formats.clock(session.seconds)).font(Theme.Typeface.callout.weight(.semibold).monospacedDigit())
                Text(Formats.count(session.breaths, "breath", "breaths")).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
