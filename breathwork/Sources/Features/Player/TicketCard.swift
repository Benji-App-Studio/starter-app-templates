import SwiftUI

/// The printed ticket: one hole for each breath (80 at most), and what it was.
struct TicketCard: View {
    let ticket: Ticket

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: 2) {
                Text(ticket.title).font(Theme.Typeface.display)
                Text(ticket.date.formatted(.dateTime.weekday(.wide).hour().minute()))
                    .font(Theme.Typeface.callout)
            }
            holes
            Divider().overlay(Theme.cardInk.opacity(0.3))
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: Theme.Spacing.md) { numbers }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) { numbers }
            }
        }
        .foregroundStyle(Theme.cardInk)
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 10)
                .fill(Theme.card)
                .shadow(color: .black.opacity(0.14), radius: 10, y: 6)
        }
        .accessibilityElement(children: .combine)
    }

    private var holes: some View {
        let shown = min(ticket.breaths, 80)
        return FlowLayout(spacing: 7) {
            ForEach(0..<shown, id: \.self) { _ in
                Capsule().fill(Theme.hole).frame(width: 7, height: 15)
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder private var numbers: some View {
        number("\(ticket.breaths)", ticket.breaths == 1 ? "breath" : "breaths")
        number(ticket.length, "of quiet")
        number("\(ticket.streak)", ticket.streak == 1 ? "day" : "days in a row")
    }

    private func number(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value).font(Theme.Typeface.title.monospacedDigit())
            Text(label).font(Theme.Typeface.caption)
        }
        .fixedSize()
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
