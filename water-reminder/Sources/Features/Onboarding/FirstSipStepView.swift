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
    @State private var breathes = false

    private var goalMl: Int { settings.goalMl(answers: model.answers) }
    private var intake: DayIntake {
        let today = DayKey.key()
        return DayIntake(drinks: drinks.filter { $0.day == today }, goalMl: goalMl)
    }

    var body: some View {
        FirstSipStage(critter: rewards.activeCritter, bands: intake.bands, goalMl: goalMl,
                      isComplete: intake.isComplete, ripples: settings.animations && !reduceMotion) {
            ZStack {
                if sipped {
                    Text(Volume.amount(intake.totalMl, in: settings.unit))
                        .font(Theme.Typeface.numeralHero)
                        .foregroundStyle(Theme.accent)
                        .contentTransition(.numericText(value: Double(intake.totalMl)))
                        .transition(.opacity.combined(with: .scale(scale: 0.9)))
                } else {
                    FirstSipTitle()
                        .transition(.opacity)
                }
            }
            .animation(Motion.step, value: sipped)
            .animation(Motion.fill, value: intake.totalMl)
        } bottom: {
            if let water = beverages.first {
                firstCup(water)
            }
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

    /// The one drink to tap, with a soft halo breathing behind it until it has been logged.
    private func firstCup(_ water: Beverage) -> some View {
        CarouselCup(beverage: water, locked: false) { adding = water }
            .background(alignment: .top) {
                Circle()
                    .fill(Theme.coral.opacity(0.35))
                    .frame(width: Theme.Size.firstSipHalo, height: Theme.Size.firstSipHalo)
                    .scaleEffect(breathes ? 1.12 : 0.94)
                    .offset(y: -Theme.Spacing.md)
                    .opacity(sipped ? 0 : 1)
                    .accessibilityHidden(true)
            }
            .scaleEffect(1.2)
            .onAppear {
                guard settings.animations, !reduceMotion else { return }
                withAnimation(Motion.halo) { breathes = true }
            }
            .animation(Motion.quick, value: sipped)
    }
}
