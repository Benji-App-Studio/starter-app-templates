import SwiftUI

/// What the counter counts, on a flat panel like the onboarding preview: the habit, the two rates
/// and the currency, each opening its sheet, and at the foot what those rates add up to in a year.
struct HabitPanel: View {
    @Environment(AppModel.self) private var model
    let onPick: (SettingsSheet) -> Void

    var body: some View {
        let profile = model.profile
        let habit = profile.habit.habit
        VStack(alignment: .leading, spacing: 0) {
            Button(action: pickHabit) {
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: habit.symbol)
                        .font(.title3)
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .background(Theme.accentWash, in: .circle)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(habit.label)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                        Text("The \(habit.freeLabel.lowercased()) counter")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Text("Change")
                        .font(Theme.Typeface.labelStrong)
                        .foregroundStyle(Theme.accentInk)
                }
                .padding(.vertical, Theme.Spacing.md)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Habit, \(habit.label)")
            .accessibilityHint("Change what the counter counts")

            Rectangle()
                .fill(Theme.hairline)
                .frame(height: Theme.Stroke.hairline)
            SettingsButtonRow(
                symbol: "calendar",
                title: "On a typical day",
                subtitle: "\(habit.unitMany.prefix(1).uppercased() + habit.unitMany.dropFirst()) you used to have",
                value: profile.unitsPerDay.formatted(),
                action: editUnits
            )
            SettingsButtonRow(
                symbol: "banknote",
                title: "Daily spend",
                subtitle: "What it used to cost",
                value: profile.currency.format(profile.costPerDay),
                action: editCost
            )
            SettingsButtonRow(symbol: "dollarsign.circle", title: "Currency", value: profile.currency.rawValue, showsDivider: false, action: pickCurrency)
            Rectangle()
                .fill(Theme.hairline)
                .frame(height: Theme.Stroke.hairline)
            HabitYear(profile: profile)
                .padding(.vertical, Theme.Spacing.md)
        }
        .padding(.horizontal, Theme.Spacing.panel)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
        }
    }

    private func pickHabit() {
        onPick(.habit)
    }

    private func editUnits() {
        onPick(.units)
    }

    private func editCost() {
        onPick(.cost)
    }

    private func pickCurrency() {
        onPick(.currency)
    }
}
