import SwiftData
import SwiftUI

/// "Log your first drink": the starter character, empty, over the drink carousel. Picking a drink opens
/// the real add sheet and logs it; the character fills, then onboarding moves on.
struct FirstSipStepView: View {
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(DrinkLog.self) private var log
    @Environment(Rewards.self) private var rewards
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Drink.loggedAt) private var drinks: [Drink]
    @Query(filter: #Predicate<Beverage> { $0.enabled && $0.free }, sort: \Beverage.order) private var beverages: [Beverage]
    @State private var adding: Beverage?
    @State private var sipped = false

    private var goalMl: Int { settings.goalMl(answers: model.answers) }
    private var intake: DayIntake {
        let today = DayKey.key()
        return DayIntake(drinks: drinks.filter { $0.day == today }, goalMl: goalMl)
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            VStack(spacing: Theme.Spacing.xs) {
                Text(sipped ? "Nice, keep it up!" : "Log your first drink")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .minimumScaleFactor(Theme.Scale.hero)
                    .contentTransition(.opacity)
                Text(sipped ? "Every drink fills your friend a little more." : "Tap a drink below to log it.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .minimumScaleFactor(Theme.Scale.hero)
                    .contentTransition(.opacity)
            }
            .multilineTextAlignment(.center)
            .padding(.top, Theme.Spacing.lg)
            .animation(Motion.step, value: sipped)
            Text(Volume.amount(intake.totalMl, in: settings.unit))
                .font(Theme.Typeface.numeralHero)
                .foregroundStyle(Theme.accent)
                .contentTransition(.numericText(value: Double(intake.totalMl)))
                .animation(Motion.fill, value: intake.totalMl)
            CritterFill(critter: rewards.activeCritter, bands: intake.bands, goalMl: goalMl,
                        isComplete: intake.isComplete, ripples: settings.animations && !reduceMotion)
                .frame(maxWidth: Theme.Size.onboardingCharacter, maxHeight: .infinity)
                .padding(.horizontal, Theme.Spacing.section)
            BeverageCarousel(critter: rewards.activeCritter, beverages: beverages, isPro: false,
                             onCritter: {}, onBeverage: { adding = $0 })
            TextAction(title: sipped ? "CONTINUE" : "SKIP", action: onNext)
                .padding(.bottom, Theme.Spacing.xs)
        }
        .onAppear { BeverageLibrary.seedIfNeeded(context: context) }
        .sheet(item: $adding) { beverage in
            AddDrinkSheet(beverage: beverage, unit: settings.unit, hapticsOn: settings.haptics) { amount in
                log.pour(amount, of: beverage, goalMl: goalMl, context: context)
                guard !sipped else { return }
                sipped = true
                Task {
                    try? await Task.sleep(for: Motion.firstSipHold + .seconds(1))
                    onNext()
                }
            }
            .presentationDetents([.large])
            .presentationCornerRadius(Theme.Radius.sheet)
        }
    }
}
