import SwiftUI

/// Home without a budget: an empty envelope and the way to fill the first ones.
struct FirstEnvelopesCard: View {
    /// There are envelopes, but nobody put money in them yet.
    let hasEnvelopes: Bool
    let fill: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var level = 0.0

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            EnvelopeView(tint: Theme.accent, level: level)
                .frame(maxWidth: 150)
            VStack(spacing: Theme.Spacing.xxs) {
                GroupTitle(hasEnvelopes ? "Your envelopes are empty" : "Put your money in envelopes")
                Text(hasEnvelopes ? "Put in what you want to spend. Then you always see what is left in each."
                     : "One for groceries, one for coffee, one for whatever you like. Then you always see what is left in each.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.center)
            PrimaryButton(title: hasEnvelopes ? "Fill them" : "Fill the first envelopes", action: fill)
        }
        .card(padding: Theme.Spacing.lg)
        .onAppear { withAnimation(reduceMotion ? nil : Motion.notes.delay(0.3)) { level = 1 } }
    }
}

/// Money of this period that has no envelope yet.
struct UnassignedCard: View {
    @Environment(AppModel.self) private var model
    let amount: Double
    let fill: () -> Void

    var body: some View {
        Button(action: fill) {
            HStack(spacing: Theme.Spacing.sm) {
                Banknote().frame(width: 56)
                Text("\(Text(model.money(amount)).fontWeight(.semibold)) is not in an envelope")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Chevron()
            }
            .card()
        }
        .buttonStyle(PressStyle())
    }
}

/// Amounts by category, without an envelope: other spending, or income.
struct TotalsCard: View {
    @Environment(AppModel.self) private var model
    let title: String
    let rows: [CategoryTotal]
    var isIncome = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            GroupTitle(title)
            VStack(spacing: 0) {
                ForEach(rows) { row in
                    MoneyRow(symbol: row.symbol, colorIndex: row.colorIndex, amount: model.money(row.amount, signed: isIncome),
                             tint: isIncome ? Theme.positive : Theme.ink) {
                        Text(row.name)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                    }
                    .padding(.vertical, Theme.Spacing.xxs)
                    .frame(minHeight: Theme.Size.row)
                    .accessibilityElement(children: .combine)
                    if row.id != rows.last?.id { RowRule(inset: Theme.Size.disc + Theme.Spacing.sm) }
                }
            }
            .rowsCard()
        }
    }
}
