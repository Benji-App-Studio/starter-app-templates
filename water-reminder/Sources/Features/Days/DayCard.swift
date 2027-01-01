import SwiftUI

/// One day's drinks. A tap on a drink changes it.
struct DayCard: View {
    let title: String
    let intake: DayIntake
    let unit: VolumeUnit
    let onDrink: (Drink) -> Void
    let onAdd: () -> Void

    var body: some View {
        Card(spacing: 0) {
            CardTitle(title)
            Text(summary)
                .font(Theme.Typeface.note)
                .foregroundStyle(Theme.secondary)
                .padding(.top, 2)
                .padding(.bottom, Theme.Spacing.xs)
            ForEach(intake.drinks.reversed()) { drink in
                Button { onDrink(drink) } label: { row(drink) }
                    .buttonStyle(SinkStyle())
                    .accessibilityHint("Changes this drink")
                RowLine(inset: 48)
            }
            Button(action: onAdd) {
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "plus")
                        .font(.body.weight(.bold))
                        .frame(width: 36)
                    Text("Add a drink").font(Theme.Typeface.strong)
                    Spacer()
                }
                .foregroundStyle(Theme.accent)
                .frame(minHeight: Theme.Size.row)
                .contentShape(.rect)
            }
            .buttonStyle(SinkStyle())
        }
    }

    private var summary: String {
        guard !intake.drinks.isEmpty else { return "No drinks on this day." }
        return "\(Volume.amount(intake.hydrationMl, in: unit)) of \(Volume.amount(intake.goalMl, in: unit)), \(intake.percent)%"
    }

    private func row(_ drink: Drink) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            CupIcon(style: drink.cup, color: drink.hex).frame(width: 36, height: 34)
            VStack(alignment: .leading, spacing: 2) {
                Text(drink.name).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                Text(drink.loggedAt, format: .dateTime.hour().minute()).font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: Theme.Spacing.xs)
            VStack(alignment: .trailing, spacing: 2) {
                Text(Volume.amount(drink.amountMl, in: unit)).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                if drink.hydration != 100 {
                    Text("counts \(Volume.amount(drink.hydrationMl, in: unit))").font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
                }
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
        .contentShape(.rect)
    }
}
