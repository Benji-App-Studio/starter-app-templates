import SwiftUI

/// The picture shared from SHARE MY WIN: the character in full colour, the day and the amount.
struct ShareCard: View {
    let critter: Critter
    let intake: DayIntake
    let unit: VolumeUnit
    let drinkCount: Int

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("\(Date.now.formatted(.dateTime.weekday(.wide))), well watered!")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
            Image(decorative: critter.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 260)
            Text(Volume.short(intake.totalMl, in: unit))
                .font(Theme.Typeface.numeralHero)
                .foregroundStyle(Theme.accent)
            Text("\(drinkCount) drinks · \(intake.percent)% of my goal")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.secondary)
            Text(AppConfig.name)
                .font(Theme.Typeface.tinyLabel)
                .foregroundStyle(Theme.muted)
                .padding(.top, Theme.Spacing.xs)
        }
        .padding(Theme.Spacing.xl)
        .frame(width: 340)
        .background(Theme.background, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
