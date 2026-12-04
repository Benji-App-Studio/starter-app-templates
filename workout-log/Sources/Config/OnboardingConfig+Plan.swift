import Foundation

/// The loader, the plan page and the nutrition pages after it.
extension OnboardingConfig {
    static let loaderTitle = "Setting everything up for you"
    static let loaderBars = ["Building your profile", "Working out calorie targets", "Putting your plan together"]
    static let loaderFootnote = "Every number here is worked out from your answers, and you can change any of them later."

    static let planLead = "All set"
    static let planTitle = "Your plan is ready"
    static func planGoal(lose: Bool) -> String { lose ? "You could lose" : "You could gain" }
    static let planSteadyGoal = "Your focus"
    static func planSteady(_ goal: FitnessGoal) -> String { goal.phrase.prefix(1).uppercased() + goal.phrase.dropFirst() }
    static let byDate = "by"
    static let dailyTitle = "Daily recommendation"
    static let dailyDetail = "You can change this any time"
    static let calories = "Calories"
    static let protein = "Protein"
    static let carbs = "Carbs"
    static let fat = "Fat"
    static let workoutTitle = "Workout plan"
    static let durationLabel = "Duration"
    static let frequencyLabel = "Frequency"
    static let equipmentLabel = "Equipment"
    static let weightTitle = "Your weight"
    static let faqTitle = "FAQ"
    static let faq: [OnboardingFAQ] = [
        OnboardingFAQ(question: "What if my goal changes?",
                      answer: "Change it in your profile. Your calories, macros and plan update to match."),
        OnboardingFAQ(question: "What if I don't reach my goal in time?",
                      answer: "The date is a guide, not a deadline. Keep logging and the plan keeps adjusting."),
        OnboardingFAQ(question: "What happens when I miss a workout?",
                      answer: "Nothing resets. Pick up the next routine when you're back."),
        OnboardingFAQ(question: "Can I change my plan?",
                      answer: "Yes. Edit routines, swap exercises and set your own days whenever you like."),
        OnboardingFAQ(question: "How was this plan made?",
                      answer: "From your answers: resting calories from height, weight, age and sex, adjusted for your training days and pace."),
        OnboardingFAQ(question: "Is this medical advice?",
                      answer: "No. It's a starting point for healthy adults. Check with a doctor before big changes to diet or training."),
    ]

    static let nutritionTrack = "Food is a big part of your goal, so logging it is quick."
    static let nutritionLog = "Type what you ate and the calories. Add protein, carbs and fat if you know them."
    static let nutritionRings = "Fill your rings each day and you'll stay on track."
    static let sampleMeals: [(slot: String, name: String, kcal: Int)] = [
        ("Breakfast", "Oats and berries", 420),
        ("Lunch", "Chicken rice bowl", 650),
        ("Snack", "Greek yogurt", 180),
    ]
    static let sampleMealName = "Chicken rice bowl"
    static let sampleMealKcal = 650
    static let sampleMacros = (protein: 45, carbs: 70, fat: 18)
    static let mealNameLabel = "Meal"
    static let mealKcalLabel = "Calories"
}
