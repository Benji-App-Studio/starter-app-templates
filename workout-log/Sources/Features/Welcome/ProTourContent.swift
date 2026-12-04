import SwiftUI

/// One Pro tour page: the headline with its gold highlight over the page's drawing. The plan, meal
/// and ring pages read the user's own answers and settings.
struct ProTourContent: View {
    let page: ProTourPage
    @Environment(AppModel.self) private var model
    @AppStorage(PaywallConfig.trialStartedKey) private var trialDays = 0

    var body: some View {
        @Bindable var model = model
        CenteredScrollPage {
            VStack(spacing: Theme.Spacing.xl) {
                if page == .trial {
                    TrialBell()
                    Text("Your \(trialDays)-day trial has started")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    Text("We'll remind you \(Formats.count(model.trialReminderDays, "day")) before it ends, so there are no surprises.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                } else {
                    Text("\(page.lead) \(Text(page.highlight).foregroundStyle(Theme.gold))\(page.tail)")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    art(model: $model)
                }
            }
        }
    }

    @ViewBuilder
    private func art(model: Bindable<AppModel>) -> some View {
        let profile = self.model.profile
        switch page {
        case .adFree:
            ProAdFreeArt()
        case .ranks:
            ProMuscleArt()
        case .plans:
            ProPlanArt(split: self.model.starterPlan.splitName, minutes: profile.durationMinutes,
                    level: profile.experience, daysPerWeek: self.model.weeklyGoal)
        case .meals:
            let macros = NutritionMath.macros(profile)
            ProMealArt(calories: NutritionMath.dailyCalories(profile), protein: macros.protein,
                    carbs: macros.carbs, fat: macros.fat)
        case .border:
            ProBorderCard(avatarAsset: profile.avatarAsset, isOn: model.proBorder)
        case .trial:
            EmptyView()
        }
    }
}
