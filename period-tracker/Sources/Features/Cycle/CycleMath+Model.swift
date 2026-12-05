import Foundation

extension CycleMath {
    /// The snapshot for the person's logged period days and their onboarding defaults.
    init(logs: [DayLog], model: AppModel, today: Date = .now) {
        self.init(
            periodDays: logs.filter(\.isPeriod).map(\.day),
            defaultPeriod: model.periodLength,
            defaultCycle: model.cycleLength,
            today: today
        )
    }
}
