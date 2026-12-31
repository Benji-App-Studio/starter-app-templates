import Foundation

/// Body measurements, the avatar pages and the weight goal.
extension OnboardingConfig {
    static let ageBubble = "How old are you?"
    static let ageRange = 13...99
    static let ageInfo = "Age sets your resting calories."

    static let heightBubble = "How tall are you?"
    static let heightRangeCm = 120...220
    static let feetInches = "ft/in"
    static let centimetres = "cm"

    static let weightBubble = "What do you weigh right now?"
    /// Kilograms in half-kilo steps on the ruler.
    static let weightRangeKg = 30.0...200.0
    static func bmiLine(_ bmi: String, _ label: String) -> String { "Your BMI is \(bmi), which is \(label)" }
    static let bmiDetail = "We use it to shape your workouts and nutrition plan."

    static let journeyOne = "This journey is all about you…"
    static let journeyTwo = "…so let's make sure you're really part of it."

    static let avatarMeetBubble = "Say hello to your own avatar."
    static let avatarMeetTitle = "Meet your avatar"
    static let avatarReflectBubble = "Your avatar grows with you and celebrates every win."
    static let avatarReflectTitle = "A reflection of you"
    static let avatarOwnBubble = "Pick the one that feels like you."
    static let avatarOwnTitle = "Make it yours"
    /// Which of the person's own avatars stands on each intro page.
    static let avatarShowcase: [OnboardingStep: Int] = [.avatarMeet: 0, .avatarReflect: 1, .avatarOwn: 2]
    static let avatarPickBubble = "Pick an avatar to start with. You can change it later."
    /// The avatar art by sex, `avatar-N`.
    static let avatars: [Sex: [Int]] = [.female: [1, 3, 5], .male: [2, 4, 6]]
    /// All avatars, the person's own first.
    static func avatars(for sex: Sex) -> [Int] {
        (avatars[sex] ?? []) + (avatars[sex == .female ? .male : .female] ?? [])
    }
    static let lookingGood = "Looking good"
    static let lookingGoodDetail = "Now let's learn a bit more about you."

    static let targetBubble = "Let's do this. What's your target weight?"
    static let targetTitle = "Set a weight goal"
    static let targetEasy = "Easy to achieve"
    static let targetHard = "A real challenge"
    static let targetSteady = "Keep it steady"
    /// A change above this share of body weight reads as a challenge.
    static let targetEasyShare = 0.15
    static func targetDetail(lose: Bool, percent: String) -> String {
        "You'll \(lose ? "lose" : "gain") \(percent) of your body weight."
    }
    static let targetSteadyDetail = "You'll hold your weight while you get stronger."

    static func realistic(change: String, lose: Bool) -> String {
        "\(lose ? "Losing" : "Gaining") \(change) is a realistic target. Let's reach it together."
    }
    static let realisticSteady = "Holding your weight while you build strength is a great target. Let's go."

    static let paceBubble = "How fast do you want to reach your goal?"
    static let paceToday = "Today"
    static let paceWeeks = [4, 8, 12, 16]
    static let paceWeeksLabel = "Weeks"
    static let paceEasy = "A steady pace you can keep up."
    static let paceHard = "This is an ambitious pace. Listen to your body."
    static let paceSteady = "No weight change planned, so pick the time frame for your first block."
}
