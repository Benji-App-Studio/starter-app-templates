import SwiftUI

/// One figure in full, with what it adds up to per day, week, month and year.
struct MetricDetailView: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.dynamicTypeSize) private var typeSize
    let metric: Metric

    var body: some View {
        SnapshotReader { math, snapshot in
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    Masthead(title: metric.title)
                    HStack(spacing: Theme.Spacing.md) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            Text(value(math))
                                .font(Theme.Typeface.numeral)
                                .foregroundStyle(Theme.accentInk)
                                .monospacedDigit()
                                .minimumScaleFactor(Theme.Scale.hero)
                                .lineLimit(1)
                            Text(explanation(math))
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if !typeSize.isAccessibilitySize {
                            metric.art.image
                                .resizable()
                                .scaledToFit()
                                .frame(width: Theme.Size.metricArt, height: Theme.Size.metricArt)
                                .accessibilityHidden(true)
                        }
                    }
                    .card()
                    if let goal = metric.goals.goals.first(where: { !$0.isReached(in: snapshot) }) {
                        TrailCard(goal: goal, progress: goal.progress(in: snapshot))
                    }
                    if metric == .smokeFree {
                        PrimaryButton(title: "Change my quit date", action: openDate)
                    } else {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            SectionTitle(title: "Forecasts")
                            VStack(spacing: 0) {
                                ForEach(Forecast.allCases) { forecast in
                                    ForecastRow(title: forecast.title, value: forecastValue(forecast, math: math),
                                                showsDivider: forecast != .year)
                                }
                            }
                            .card(padding: Theme.Spacing.md)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.background, for: .navigationBar)
        .toolbarBackgroundVisibility(.visible, for: .navigationBar)
    }

    private func value(_ math: QuitMath) -> String {
        switch metric {
        case .smokeFree: Goal.duration(days: math.days)
        case .money: Currency.format(math.moneySaved, code: model.profile.currencyCode)
        case .units: math.unitsAvoided.formatted(.number.precision(.fractionLength(0)))
        case .time: Goal.duration(days: math.minutesSaved / 1_440)
        }
    }

    private func explanation(_ math: QuitMath) -> String {
        switch metric {
        case .smokeFree:
            if let date = math.quitDate {
                return "Counting since \(date.formatted(date: .long, time: .shortened))."
            }
            return "Set your quit date to start the counter."
        case .money:
            return "Based on \(Currency.format(model.profile.packCost, code: model.profile.currencyCode, fractions: true)) for a pack of \(model.profile.perPack). What you spend on substitutes is taken off the amount saved."
        case .units:
            return "Based on \(model.profile.perDay) cigarettes a day, minus any you logged."
        case .time:
            return "About \(Int(ProgramConfig.minutesPerUnit)) minutes for each cigarette you don't smoke."
        }
    }

    private func forecastValue(_ forecast: Forecast, math: QuitMath) -> String {
        switch metric {
        case .smokeFree: return ""
        case .money:
            // Cents are shown when there are any ($7.50 a day), so a week is seven times a day.
            let amount = math.moneyPerDay * forecast.days
            return Currency.format(amount, code: model.profile.currencyCode, fractions: amount != amount.rounded())
        case .units: return (math.unitsPerDay * forecast.days).formatted(.number.precision(.fractionLength(0)))
        case .time:
            // A forecast is rounded to the nearest day; elapsed time (above) never rounds up.
            let days = math.minutesPerDay * forecast.days / 1_440
            return Goal.duration(days: days < 1 ? days : days.rounded())
        }
    }

    private func openDate() {
        router.open(.quitDate)
    }
}
