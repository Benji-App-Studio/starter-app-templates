import Foundation

/// One target on a category's timeline.
nonisolated struct Goal: Identifiable, Hashable, Sendable {
    let category: GoalCategory
    let index: Int

    var id: String { "\(category.rawValue)-\(index)" }
    var target: Double { category.targets[index] }

    func progress(in snapshot: ProgressSnapshot) -> Double {
        min(1, max(0, snapshot.value(for: category.metric) / target))
    }

    func isReached(in snapshot: ProgressSnapshot) -> Bool {
        snapshot.value(for: category.metric) >= target
    }

    func title(currencyCode: String) -> String {
        switch category {
        case .progress: "Smoke-free for \(Self.duration(days: target))"
        case .money: "Save \(Currency.format(target, code: currencyCode))"
        case .units: target == 1 ? "1 cigarette not smoked" : "\(Int(target).formatted()) cigarettes not smoked"
        case .time: target == 1 ? "1 hour given back" : "\(Int(target).formatted()) hours given back"
        case .cravings: target == 1 ? "Overcome your first craving" : "Overcome \(Int(target)) cravings"
        case .wellbeing: target == 1 ? "Your first daily check-in" : "\(Int(target)) daily check-ins"
        case .breathing: target == 1 ? "Your first breathing exercise" : "\(Int(target)) breathing exercises"
        case .explore: target == 1 ? "Read your first article" : "Read \(Int(target)) articles"
        case .trophies: target == 1 ? "Win your first trophy" : "Win \(Int(target)) trophies"
        }
    }

    static func duration(days: Double) -> String {
        if days < 1 {
            let hours = Int((days * 24).rounded())
            return hours == 1 ? "1 hour" : "\(hours) hours"
        }
        if days >= 365, days.truncatingRemainder(dividingBy: 365) == 0 {
            let years = Int(days / 365)
            return years == 1 ? "1 year" : "\(years) years"
        }
        if days >= 60, days.truncatingRemainder(dividingBy: 30) == 0 {
            return "\(Int(days / 30)) months"
        }
        if days == 30 { return "1 month" }
        if days >= 7, days.truncatingRemainder(dividingBy: 7) == 0 {
            let weeks = Int(days / 7)
            return weeks == 1 ? "1 week" : "\(weeks) weeks"
        }
        let whole = Int(days)
        return whole == 1 ? "1 day" : "\(whole) days"
    }
}
