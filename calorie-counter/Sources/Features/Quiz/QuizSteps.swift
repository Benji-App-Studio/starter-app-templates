import Foundation

/// The quiz in order. Edit the words and options here. Every answer is used by the app:
///
/// - `goal`, `gender`, `body` (age, height, weight), `target` (target, pace), `active`, `workouts`: the calories of a day
/// - `conditions`: no deficit, no fasting, or salt first (`Care`)
/// - `eating`, `avoid`: which recipes show, and the order of the food list
/// - `hardMeal`: the first reminder; `snacking`: a bigger share for snacks; `triggers`, `learning`: the order of the lessons
/// - `extras`: the tiles on the day page
enum QuizSteps {
    static let all: [QuizStep] = [
        QuizStep(id: "welcome", kind: .welcome, mood: .wave),
        QuizStep(id: "name", kind: .name),
        QuizStep(id: "goal", kind: .question(QuizQuestion(
            title: "What do you want to do?",
            detail: "This decides how big your donut is.",
            options: Goal.allCases.map { QuizOption($0.rawValue, $0.label) }
        )), mood: .think),
        QuizStep(id: "gender", kind: .question(QuizQuestion(
            title: "Which one fits you?",
            detail: "Bodies use energy in different ways. The formula needs it.",
            options: [QuizOption("female", "Woman"), QuizOption("male", "Man"), QuizOption("nonbinary", "Non-binary"),
                      QuizOption("private", "I would rather not say")]
        ))),
        QuizStep(id: "body", kind: .body, mood: .point),
        QuizStep(id: "conditions", kind: .question(QuizQuestion(
            title: "Does one of these apply to you?",
            detail: "Your plan gets more careful. The answer stays on this iPhone.",
            options: [QuizOption("pregnancy", "Pregnant or breastfeeding"),
                      QuizOption("eatingdisordersanorexiabulimia", "An eating disorder, now or before"),
                      QuizOption("diabetes", "Diabetes"),
                      QuizOption("hypertensionorhighbloodpressure", "High blood pressure"),
                      QuizOption("none", "None of these")],
            allowsSeveral: true, exclusive: "none"
        )), mood: .hug),
        QuizStep(id: "target", kind: .target, mood: .think, include: { $0.asksTarget }),
        QuizStep(id: "active", kind: .question(QuizQuestion(
            title: "How is a normal day?",
            options: [QuizOption("seated", "Mostly sitting", "Desk, car, sofa"),
                      QuizOption("active", "Mostly moving", "On your feet for many hours")]
        )), mood: .walk),
        QuizStep(id: "workouts", kind: .question(QuizQuestion(
            title: "How often do you work out?",
            options: [QuizOption("none", "Not at all"), QuizOption("less", "Now and then"), QuizOption("1-2", "1 or 2 days a week"),
                      QuizOption("3-5", "3 to 5 days a week"), QuizOption("6-7", "6 or 7 days a week")]
        )), mood: .cheer),
        QuizStep(id: "eating", kind: .question(QuizQuestion(
            title: "How do you eat?",
            detail: "You see recipes that fit.",
            options: [QuizOption("all", "A bit of everything"), QuizOption("pescatarian", "Fish, no meat"),
                      QuizOption("vegetarian", "Vegetarian"), QuizOption("vegan", "Vegan")]
        )), mood: .eat),
        QuizStep(id: "avoid", kind: .question(QuizQuestion(
            title: "Is there food you avoid?",
            detail: "Recipes with it stay away, and in the food list it comes last.",
            options: [QuizOption("none", "No, I eat it all"), QuizOption("gluten", "Gluten"), QuizOption("dairy", "Milk and cheese"), QuizOption("nuts", "Nuts"),
                      QuizOption("egg", "Eggs"), QuizOption("fish", "Fish and seafood"), QuizOption("soy", "Soy")],
            allowsSeveral: true, exclusive: "none"
        ))),
        QuizStep(id: "hardMeal", kind: .question(QuizQuestion(
            title: "Which meal is the hardest to keep in hand?",
            detail: "Berry can remind you of that one first.",
            options: [QuizOption("breakfast", "Breakfast"), QuizOption("lunch", "Lunch"), QuizOption("dinner", "Dinner")]
        )), mood: .think),
        QuizStep(id: "snacking", kind: .question(QuizQuestion(
            title: "Do you eat between meals?",
            detail: "If you do, your plan keeps more room for it. No guilt.",
            options: QuizOption.yesNo
        )), mood: .eat),
        QuizStep(id: "triggers", kind: .question(QuizQuestion(
            title: "What makes you reach for a snack?",
            detail: "The lessons about it come first.",
            options: [QuizOption("hunger", "Hunger"), QuizOption("boredom", "Nothing to do"), QuizOption("stress", "Stress"),
                      QuizOption("seeingfood", "I see it, I eat it"), QuizOption("strongemotions", "Strong feelings")],
            allowsSeveral: true
        )), mood: .think, include: { $0.snacks }),
        QuizStep(id: "extras", kind: .question(QuizQuestion(
            title: "What else goes on your day page?",
            detail: "You can change this at any time.",
            options: [QuizOption("water", "Glasses of water"), QuizOption("activity", "Moving and sport"),
                      QuizOption("fasting", "Fasting hours"), QuizOption("none", "Only food, please")],
            allowsSeveral: true, exclusive: "none"
        ))),
        QuizStep(id: "learning", kind: .question(QuizQuestion(
            title: "What would you like to know more about?",
            detail: "Your lessons start there.",
            options: LessonTopic.allCases.map { QuizOption($0.rawValue, $0.title) },
            allowsSeveral: true
        )), mood: .point),
        QuizStep(id: "plan", kind: .plan, mood: .cheer),
    ]

    static func step(_ id: String) -> QuizStep? { all.first { $0.id == id } }

    /// The question with the options that this person can have.
    static func question(_ step: QuizStep, answers: QuizAnswers) -> QuizQuestion? {
        guard case let .question(question) = step.kind else { return nil }
        guard step.id == "extras", !answers.care.allowsFasting else { return question }
        return QuizQuestion(title: question.title, detail: question.detail, options: question.options.filter { $0.id != "fasting" },
                            allowsSeveral: true, exclusive: question.exclusive)
    }
}
