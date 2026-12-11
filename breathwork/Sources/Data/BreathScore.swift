import Foundation

/// Turns the breath test's exhale time into a 0–100 score. A practice number, not a health measure:
/// it rises quickly at first and flattens out, so 5 s ≈ 46, 10 s ≈ 71, 20 s ≈ 92.
nonisolated enum BreathScore {
    static func score(seconds: Double) -> Int {
        guard seconds > 0 else { return 0 }
        return min(100, Int((100 * (1 - exp(-seconds / 8))).rounded()))
    }

    static func note(for score: Int) -> String {
        switch score {
        case ..<35: "A starting point. Slow exhales get longer with a little practice."
        case ..<60: "A good base. A few minutes a day stretches it further."
        case ..<80: "Strong and steady. Keep the habit going."
        default: "Long and controlled. Keep it there."
        }
    }
}
