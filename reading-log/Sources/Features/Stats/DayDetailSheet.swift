import SwiftUI

/// One day from the calendar: the date and the sessions finished on it.
struct DayDetailSheet: View {
    let day: CalendarDay
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: day.date.formatted(date: .long, time: .omitted)) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionLabel(title: "Finished reading session\(day.sessions.count == 1 ? "" : "s")")
                    ForEach(day.sessions) { session in
                        SessionRow(session: session)
                            .padding(Theme.Spacing.sm)
                            .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.row))
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
    }
}
