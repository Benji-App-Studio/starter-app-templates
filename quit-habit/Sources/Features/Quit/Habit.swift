import Foundation

/// A habit preset: what the counter counts and how it talks about it. Edit the presets to fit your
/// audience; keep them about time, money and units, never about health.
nonisolated struct Habit: Identifiable, Hashable {
    let id: HabitID
    let label: String
    /// SF Symbol for rows and the onboarding preview.
    let symbol: String
    /// Shown over the counter, e.g. "Smoke-free".
    let freeLabel: String
    let unitOne: String
    let unitMany: String
    /// What not having it is called: "not smoked", "not drunk".
    let avoidedLabel: String
    /// Starting units per day for each `amount` answer.
    let unitsPerDay: [AmountID: Int]

    static func preset(_ id: HabitID) -> Habit {
        switch id {
        case .smoking:
            Habit(id: .smoking, label: "Smoking", symbol: "smoke", freeLabel: "Smoke-free",
                  unitOne: "cigarette", unitMany: "cigarettes", avoidedLabel: "not smoked",
                  unitsPerDay: [.light: 4, .moderate: 10, .heavy: 20, .constant: 30])
        case .vaping:
            Habit(id: .vaping, label: "Vaping", symbol: "aqi.medium", freeLabel: "Vape-free",
                  unitOne: "puff", unitMany: "puffs", avoidedLabel: "not taken",
                  unitsPerDay: [.light: 40, .moderate: 120, .heavy: 250, .constant: 400])
        case .drinking:
            Habit(id: .drinking, label: "Drinking", symbol: "wineglass", freeLabel: "Alcohol-free",
                  unitOne: "drink", unitMany: "drinks", avoidedLabel: "not drunk",
                  unitsPerDay: [.light: 1, .moderate: 2, .heavy: 4, .constant: 7])
        case .other:
            Habit(id: .other, label: "Something else", symbol: "circle.dotted", freeLabel: "Free",
                  unitOne: "time", unitMany: "times", avoidedLabel: "skipped",
                  unitsPerDay: [.light: 1, .moderate: 3, .heavy: 6, .constant: 12])
        }
    }

    /// "12 cigarettes", "1 drink". Counts are floored, as the counter only shows whole units.
    func units(_ count: Double) -> String {
        let whole = Int(count.rounded(.down))
        return "\(whole.formatted()) \(whole == 1 ? unitOne : unitMany)"
    }

    /// "Not smoked": the avoided label as a caption.
    var avoidedCaption: String {
        avoidedLabel.prefix(1).uppercased() + avoidedLabel.dropFirst()
    }

    /// "Cigarettes not smoked": the caption under a bare unit count.
    var unitsAvoidedCaption: String {
        unitMany.prefix(1).uppercased() + unitMany.dropFirst() + " " + avoidedLabel
    }
}
