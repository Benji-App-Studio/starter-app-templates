import SwiftData
import SwiftUI

/// The last seven days before today. The days are free; what they mean is Premium.
struct WeekCard: View {
    let today: Int
    let onLock: () -> Void
    @Environment(AppModel.self) private var model
    @Query private var logs: [FoodLog]

    init(today: Int, onLock: @escaping () -> Void) {
        self.today = today
        self.onLock = onLock
        let first = DayKey.shift(today, by: -7)
        _logs = Query(filter: #Predicate { $0.day >= first && $0.day < today })
    }

    var body: some View {
        let review = WeekReview(logs: logs, goal: model.dailyTarget, macros: model.macroTargets)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            SectionTitle(text: "Your last seven days")
            HStack(spacing: 0) {
                let sums = Dictionary(logs.map { ($0.day, $0.calories) }, uniquingKeysWith: +)
                ForEach((1...7).reversed(), id: \.self) { back in
                    let day = DayKey.shift(today, by: -back)
                    VStack(spacing: 3) {
                        MiniDonut(eaten: Double(sums[day] ?? 0) / Double(model.dailyTarget), size: 36)
                        Text(DayKey.date(for: day), format: .dateTime.weekday(.narrow)).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(review.loggedDays) of 7 days logged")
            if review.loggedDays == 0 {
                Text("Your first full day shows up here tomorrow.").font(Theme.Typeface.body).foregroundStyle(Theme.body)
            } else if model.entitled {
                details(review)
            } else {
                Button("See what your week says", systemImage: "lock.fill", action: onLock).buttonStyle(.chip)
            }
        }
        .card()
    }

    private func details(_ review: WeekReview) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            fact("A normal day", "\(review.average.formatted()) kcal")
            fact("Close to your goal", "\(review.steadyDays) of \(review.loggedDays.counted("day"))")
            if let biggest = review.biggestMeal { fact("Biggest meal", "\(biggest.meal.label), \(biggest.share)%") }
            if let first = review.favorites.first { fact("Most often", "\(first.name), \(first.times)×") }
            Text(review.tip)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.inset, in: .rect(cornerRadius: Theme.Radius.tile, style: .continuous))
        }
    }

    private func fact(_ name: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(name).font(Theme.Typeface.body).foregroundStyle(Theme.body)
            Spacer(minLength: Theme.Spacing.sm)
            Text(value).font(Theme.Typeface.strong).foregroundStyle(Theme.ink).multilineTextAlignment(.trailing)
        }
        .accessibilityElement(children: .combine)
    }
}
