import Foundation

/// When fasting needs a doctor first. Anyone with one of these gets a candle of 12 hours at most, which is a normal
/// night, and no weight goal. Keep these rules and words in every version of the app.
nonisolated enum CareConfig {
    static let longestHours = 12
    /// Ids of the answer "concerns" that call for care, with the words of the question.
    static let concerns: [(id: String, title: String)] = [
        ("under18", "I am under 18"),
        ("bloodSugar", "Diabetes, or trouble with blood sugar"),
        ("eatingDisorder", "An eating disorder, now or before"),
        ("medicine", "Medicine that I take with food"),
    ]
    static let title = "Ask your doctor first"
    static let text = "Long fasts are not for everyone. They can harm you in pregnancy, while nursing, under 18, with diabetes, with some medicines, or after an eating disorder."
    static let limit = "Until you have talked to your doctor, your candle is 12 hours at most: a normal night without food. There is no weight goal."
    @MainActor static let always = "Stop and eat when you feel unwell. \(AppConfig.name) keeps time. It is not medical advice."
}
