import Foundation

/// The goal worked out line by line, so the plan step can show sums that add up.
struct GoalBreakdown {
    let weightKg: Int
    let baseMl: Int
    let activityMl: Int
    let climateMl: Int
    /// What rounding to 50 ml (and the 1–6 litre limits) added or took away.
    let adjustmentMl: Int
    let goalMl: Int

    init(answers: [String: String]) {
        weightKg = answers["weight"].flatMap { GoalMath.weightKg[$0] } ?? GoalMath.fallbackKg
        baseMl = weightKg * GoalMath.mlPerKg
        activityMl = answers["activity"].flatMap { GoalMath.activityMl[$0] } ?? 0
        climateMl = answers["climate"].flatMap { GoalMath.climateMl[$0] } ?? 0
        let raw = baseMl + activityMl + climateMl
        goalMl = GoalMath.clamp(GoalMath.rounded(raw))
        adjustmentMl = goalMl - raw
    }
}
