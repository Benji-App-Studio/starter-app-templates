import Foundation

/// The fifteen onboarding steps: welcome, four features, five questions, the habit curve, three
/// yes-steps and the promise. Edit the copy here; the views follow.
enum OnboardingConfig {
    static let welcomeTitle = "Build habits that stick"
    static let welcomeMessage = "Small daily steps, a gentle streak, and a clear view of how far you have come."
    static let welcomeCTA = "Start Now"
    /// The laurel lines on the welcome. Keep them true: no user counts or ratings you cannot show.
    static let welcomeBadges: [(title: String, line: String)] = [
        ("One dot a day", "Small steps that add up"),
        ("No guilt streaks", "Skip a day, keep your run"),
        ("Yours alone", "Habits stay on your phone"),
    ]

    static let graphTitle = "Habits get easier with time"
    static let graphMessage = "Most people feel resistance first. Keep going and it starts to run on its own."
    static let graphStages = ["Trigger", "Resistance", "Stabilization", "Automaticity"]
    static let graphDays = ["7 days", "21 days", "66 days", "67+ days"]

    static let promiseTitle = "I promise I will"
    static let promises = [
        "Show up for myself every day",
        "Start small and keep it simple",
        "Be kind to myself on hard days",
        "Celebrate every little win",
        "Keep going, one dot at a time",
    ]

    static let steps: [OnboardingStep] = [
        .welcome,
        .feature(.record),
        .feature(.review),
        .feature(.together),
        .feature(.journey),
        .question(OnboardingQuestion(
            id: "struggles", title: "Which of these often happens to you?",
            options: ["No clear goals", "I put things off", "I often feel stressed", "Hard to stick to plans", "Hard to finish on time"],
            glyphs: ["🧭", "🐌", "😮‍💨", "🧩", "⏳"],
            multiple: true)),
        .question(OnboardingQuestion(
            id: "procrastinate", title: "Do you often procrastinate?",
            options: ["Never", "Rarely", "Sometimes", "Often"],
            glyphs: ["😎", "🙂", "😅", "🫠"])),
        .question(OnboardingQuestion(
            id: "act", title: "When do you act after setting a goal?",
            options: ["Right away", "Later, in 1 to 3 days", "When the time feels right", "When reminded", "At the last minute"],
            glyphs: ["🚀", "📆", "🌤️", "🔔", "🏃"])),
        .question(OnboardingQuestion(
            id: "why", title: "If you do not act right away, why?",
            options: ["Not prepared enough", "Afraid it will not work", "No clear first step", "Nobody checks in on me", "Low motivation"],
            glyphs: ["🎒", "😬", "👣", "👀", "🔋"],
            multiple: true)),
        .question(OnboardingQuestion(
            id: "drive", title: "What drives you to build good habits?",
            options: ["Reach my goals", "Feel better", "Improve my health", "Become who I want to be"],
            glyphs: ["🎯", "😊", "🌿", "🌱"],
            multiple: true)),
        .graph,
        .confirm("Want to plan your day better?", image: "dot-think"),
        .confirm("Want to feel happier and healthier?", image: "dot-heart"),
        .confirm("Want to become a better you?", image: "dot-proud"),
        .promise,
    ]
}
