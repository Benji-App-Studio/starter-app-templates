import Foundation

/// The quiz in order: 63 steps from the welcome screen to the money-back promise, in four sections.
/// Edit copy and options here; the engine renders each kind. Answer ids read elsewhere: `name`,
/// `goal`, `gender`, `age`, `height`, `weight`, `target`, `pace`, `units`, `active`, `workouts`.
enum QuizSteps {
    private static let app = AppConfig.name

    static let all: [QuizStep] = profile + environment + habits + needs + closing

    // MARK: Goal & profile

    private static let profile: [QuizStep] = [
        QuizStep("welcome", nil, .welcome),
        QuizStep("carousel", nil, .carousel),
        QuizStep("name", nil, .name),
        QuizStep("goal", nil, .choice(QuizQuestion(
            id: "goal",
            lead: { "Hello \($0.displayName)!" },
            title: { _ in "So, what brings you here?" },
            options: { _ in Goal.allCases.map { QuizOption($0.rawValue, $0.label) } }
        ))),
        QuizStep("heard", .profile, .choice(QuizQuestion(
            id: "heard",
            title: { _ in "How did you hear about \(app)?" },
            options: { _ in QuizOption.list("Instagram / Facebook", "TikTok", "YouTube", "App Store", "Friends / Family",
                                  "Influencer", "Online search (Google, etc.)", "Ad in another app", "Doctors / Health professionals", "Other") }
        ))),
        QuizStep("reasons", .profile, .choice(QuizQuestion(
            id: "reasons", layout: .multi,
            lead: { answers in
                switch answers.goal {
                case .lose: "We all have different reasons to lose weight. What are yours?"
                case .recomp, .muscle: "We all have different reasons to get stronger. What are yours?"
                case .healthy: "We all have different reasons to eat better. What are yours?"
                }
            },
            title: { _ in "This helps us keep you motivated towards your goal." },
            options: { _ in QuizOption.list("Feel better in my body", "Be healthier", "Get in shape", "Fit in my old clothes",
                                  "Have more energy", "Move better or improve at a sport", "Feel more confident") }
        ))),
        QuizStep("basics", .profile, .info(QuizInfo(
            art: "berry-wave",
            title: { _ in "You are in the right place! Now let's get to know you." },
            body: { _ in "We need a few basics to start shaping your plan." }
        ))),
        QuizStep("gender", .profile, .choice(QuizQuestion(
            id: "gender", layout: .pills,
            title: { _ in "What is your gender?" },
            options: { _ in [QuizOption("male", "Male"), QuizOption("female", "Female"),
                             QuizOption("nonbinary", "Non-binary"), QuizOption("private", "Prefer not to say")] }
        ))),
        QuizStep("body", .profile, .body),
        QuizStep("target", .profile, .target, include: { $0.goal.asksTargetWeight }),
        QuizStep("dietChart", nil, .dietChart),
        QuizStep("event", .profile, .choice(QuizQuestion(
            id: "event",
            lead: { _ in "Something to look forward to can be a big motivator." },
            title: { _ in "Do you have an important event coming up?" },
            options: { _ in QuizOption.list("Vacation", "Wedding", "Holiday", "Reunion", "Birthday", "Other")
                + [QuizOption("none", "No, I don't have an event")] }
        ))),
        QuizStep("eventDate", .profile, .eventDate, include: { ($0["event"] ?? "none") != "none" }),
        QuizStep("lifestyle", .profile, .choice(QuizQuestion(
            id: "lifestyle",
            lead: { _ in "Your daily life affects your weight." },
            title: { _ in "How would you describe your lifestyle?" },
            options: { _ in [QuizOption("student", "Student"), QuizOption("parttime", "Employed part-time"),
                             QuizOption("fulltime", "Employed full-time"), QuizOption("notemployed", "Not employed"),
                             QuizOption("retired", "Retired")] }
        ))),
        QuizStep("minutes", .profile, .choice(QuizQuestion(
            id: "minutes",
            lead: { _ in "We'll fit your plan into your daily routine." },
            title: { _ in "How much time do you want to spend on \(app) each day?" },
            options: { _ in [QuizOption("5", "0-5 min"), QuizOption("10", "5-10 min"), QuizOption("15", "10-15 min")] }
        )), feedback: QuizFeedback(
            systemImage: "clock.badge.checkmark",
            title: "Your plan has been updated!",
            body: { "\(app) adapts to you: your plan won't take more than \($0["minutes"] ?? "5") minutes a day." }
        )),
        QuizStep("diet", .profile, .choice(QuizQuestion(
            id: "diet", layout: .yesNo,
            title: { _ in "Do you have any dietary restrictions or food allergies?" },
            art: "spot-fruit-mix",
            options: { _ in QuizOption.yesNo }
        ))),
        QuizStep("conditions", .profile, .choice(QuizQuestion(
            id: "conditions", layout: .multi,
            title: { _ in "Have you ever had any of the following conditions?" },
            options: { _ in QuizOption.list("Hypertension or high blood pressure", "Diabetes", "Depression", "Eating disorders (anorexia, bulimia)", "Other")
                + [QuizOption("none", "None")] },
            exclusive: "none"
        ))),
        QuizStep("consent", .profile, .consent),
        QuizStep("account", .profile, .account),
        QuizStep("loader", nil, .loader),
        QuizStep("quote", nil, .quote),
        QuizStep("prediction1", nil, .prediction(update: 0)),
    ]

    // MARK: Your environment

    private static let environment: [QuizStep] = [
        QuizStep("environmentIntro", .environment, .info(QuizInfo(
            art: "spot-water-salad",
            title: { _ in "Your environment has a huge impact on reaching your goal." },
            body: { _ in "The next questions help us understand what will and won't fit your life." }
        ))),
        QuizStep("home", .environment, .choice(QuizQuestion(
            id: "home",
            lead: { "\($0.cohort) might need a different approach depending on where they live." },
            title: { "Where do you live, \($0.displayName)?" },
            options: { _ in QuizOption.list("In the city", "In the suburbs", "In the countryside", "Other") }
        ))),
        QuizStep("parent", .environment, .choice(QuizQuestion(
            id: "parent", layout: .yesNo,
            lead: { _ in "Having kids changes everything!" },
            title: { _ in "Are you the parent or guardian of a teen or young child?" },
            options: { _ in QuizOption.yesNo }
        ))),
        QuizStep("makeTime", .environment, .choice(QuizQuestion(
            id: "makeTime", layout: .yesNo,
            lead: { answers in
                switch answers["lifestyle"] {
                case "student": "Studying can take up more of your day than people think."
                case "parttime": "Part-time work can be flexible, but that doesn't always mean free time."
                case "fulltime": "A full-time job leaves less room in the day than you'd like."
                case "retired": "Retirement brings time, but routines matter more than ever."
                default: "Every day has its own rhythm."
                }
            },
            title: { _ in "Are you able to make time for the things that truly matter to you?" },
            options: { _ in QuizOption.yesNo }
        ))),
        QuizStep("active", .environment, .choice(QuizQuestion(
            id: "active",
            title: { _ in "In a typical day, are you mostly active or seated?" },
            options: { _ in [QuizOption("active", "Active"), QuizOption("seated", "Seated")] }
        )), feedback: QuizFeedback(
            systemImage: "flame",
            title: "Your nutrition goal has been updated!",
            body: { _ in "We take your daily activity into account in your plan." }
        )),
        QuizStep("money", .environment, .choice(QuizQuestion(
            id: "money", layout: .yesNo,
            title: { _ in "Would you say money is a factor in your health journey?" },
            art: "spot-piggy",
            options: { _ in QuizOption.yesNo }
        ))),
        QuizStep("support", .environment, .choice(QuizQuestion(
            id: "support", layout: .yesNo,
            title: { _ in "Do you feel supported by your loved ones on this journey?" },
            art: "berry-heart",
            options: { _ in QuizOption.yesNo }
        ))),
        QuizStep("buddy", .environment, .choice(QuizQuestion(
            id: "buddy", layout: .yesNo,
            lead: { _ in "Support makes every goal easier." },
            title: { _ in "Would you like tips to find a buddy working towards a similar goal?" },
            options: { _ in QuizOption.yesNo }
        )), feedback: QuizFeedback(
            systemImage: "person.2",
            title: "Added to your plan!",
            body: { _ in "We'll share simple ways to team up with a friend. Goals feel lighter shared :)" },
            when: { $0["buddy"] == "yes" }
        )),
        QuizStep("gotYourBack", .environment, .info(QuizInfo(
            art: "berry-heart",
            title: { "We've got your back, \($0.displayName)" },
            body: { _ in "\(app) adapts to your days, not the other way round." }
        ))),
        QuizStep("lifeEvents", .environment, .choice(QuizQuestion(
            id: "lifeEvents", layout: .multi,
            title: { _ in "In the last few years, has a life event led you to gain weight?" },
            options: { _ in QuizOption.list("Menopause", "Pregnancy", "A pandemic lockdown", "Marriage or relationship",
                                  "Work/life balance", "Mental health or stress", "Family life", "Hormonal disorder",
                                  "Quitting smoking", "Medication or illness", "Other")
                + [QuizOption("none", "None of the above")] },
            exclusive: "none"
        ))),
        QuizStep("tried", .environment, .choice(QuizQuestion(
            id: "tried", layout: .yesNo,
            title: { answers in answers.goal == .lose ? "Have you tried to lose weight before?" : "Have you tried to change your eating before?" },
            art: "spot-notebook",
            options: { _ in QuizOption.yesNo }
        ))),
        QuizStep("pastMethods", .environment, .choice(QuizQuestion(
            id: "pastMethods", layout: .multi,
            title: { _ in "The last time you tried, what did you do?" },
            options: { _ in QuizOption.list("Eat balanced", "Intermittent fasting", "Calorie counting", "Gym", "Nutritionist",
                                  "Restrictive dieting", "Weight-loss surgery", "Weight loss app", "Other") }
        )), include: { $0["tried"] == "yes" }),
        QuizStep("lastAttempt", .environment, .choice(QuizQuestion(
            id: "lastAttempt",
            title: { _ in "Was your last attempt successful?" },
            options: { _ in [QuizOption("yes", "Yes, without a doubt"), QuizOption("hard", "Yes, but it was hard"),
                             QuizOption("no", "No, it didn't work out")] }
        )), include: { $0["tried"] == "yes" }),
        QuizStep("prediction2", nil, .prediction(update: 1)),
        QuizStep("together", .environment, .info(QuizInfo(
            art: "berry-selfie",
            title: { _ in "\(app) is better together" },
            body: { _ in "Sharing your goal with a friend makes it easier to keep going on the hard days." }
        ))),
        QuizStep("inviteAsk", .environment, .choice(QuizQuestion(
            id: "inviteAsk", layout: .yesNo,
            lead: { _ in "Doing it with someone you know keeps you both on track." },
            title: { _ in "Would you like to invite a friend or family member?" },
            options: { _ in QuizOption.yesNo }
        ))),
        QuizStep("invite", .environment, .invite, include: { $0["inviteAsk"] == "yes" }),
    ]

    // MARK: Your habits & behaviour

    private static let habits: [QuizStep] = [
        QuizStep("habitsIntro", .habits, .info(QuizInfo(
            art: "spot-carrot-rice",
            title: { _ in "Almost done! Let's talk about your food and activity." },
            body: { _ in "For most people, a balanced diet with nothing off-limits is enough to see results. Let's see if that's you." }
        ))),
        QuizStep("snacking", .habits, .choice(QuizQuestion(
            id: "snacking", layout: .yesNo,
            title: { _ in "Would you say snacking is an issue for you?" },
            art: "food-banana",
            options: { _ in QuizOption.yesNo }
        ))),
        QuizStep("triggers", .habits, .choice(QuizQuestion(
            id: "triggers", layout: .multi,
            title: { _ in "What usually makes you reach for a snack?" },
            options: { _ in QuizOption.list("Boredom", "Hunger", "Seeing food", "Stress", "Strong emotions", "Other") }
        )), include: { $0["snacking"] == "yes" }),
        QuizStep("snackInfo", .habits, .info(QuizInfo(
            art: "berry-think",
            title: { _ in "No worries. We've all been there!" },
            body: { _ in "Stopping snacking is easier said than done. Knowing why you snack is already the first step. Next time a craving hits, don't fight it: just take a moment to notice why it's there." }
        )), include: { $0["snacking"] == "yes" }),
        QuizStep("dietState", .habits, .choice(QuizQuestion(
            id: "dietState",
            title: { _ in "Which statement fits you best?" },
            options: { _ in [QuizOption("healthy", "My diet is mostly healthy"), QuizOption("work", "My diet needs a lot of work")] }
        ))),
        QuizStep("hardMeal", .habits, .choice(QuizQuestion(
            id: "hardMeal",
            title: { _ in "When is it hardest for you to eat healthy?" },
            options: { _ in QuizOption.list("Breakfast", "Lunch", "Dinner") }
        ))),
        QuizStep("hardWhy", .habits, .choice(QuizQuestion(
            id: "hardWhy", layout: .multi,
            title: { _ in "Why?" },
            options: { _ in QuizOption.list("It's hard to eat differently from everyone else", "I don't have time to cook",
                                  "I don't know what is healthy", "Healthy food is hard to find", "Other") }
        ))),
        QuizStep("soda", .habits, .choice(QuizQuestion(
            id: "soda",
            title: { _ in "How often do you drink soda?" },
            options: { _ in QuizOption.list("All day, every day", "Most days", "4-5 times a week", "About once a week", "Not that often") }
        ))),
        QuizStep("prediction3", nil, .prediction(update: 2)),
        QuizStep("willing", .habits, .choice(QuizQuestion(
            id: "willing", layout: .multi,
            title: { _ in "What are you willing to do to reach your goal?" },
            options: { _ in QuizOption.list("Count calories", "Follow a structured diet", "Move more", "Try fasting", "Other") }
        ))),
        QuizStep("workouts", .habits, .choice(QuizQuestion(
            id: "workouts",
            title: { _ in "Do you work out?" },
            options: { _ in [QuizOption("6-7", "6-7 days a week"), QuizOption("3-5", "3-5 days a week"),
                             QuizOption("1-2", "1-2 days a week"), QuizOption("less", "Less than that"),
                             QuizOption("none", "Not at all")] }
        ))),
        QuizStep("workoutPlan", .habits, .choice(QuizQuestion(
            id: "workoutPlan", layout: .yesNo,
            title: { _ in "Would you like a simple workout routine in your plan?" },
            art: "spot-workout",
            options: { _ in QuizOption.yesNo }
        )), feedback: QuizFeedback(
            systemImage: "dumbbell",
            title: "Added to your plan!",
            body: { _ in "You'll get short workouts matched to your goal and level, to feel the benefits sooner." },
            when: { $0["workoutPlan"] == "yes" }
        )),
        QuizStep("fitness", .habits, .choice(QuizQuestion(
            id: "fitness",
            title: { _ in "What is your fitness level?" },
            options: { _ in QuizOption.list("Beginner", "Intermediate", "Advanced", "Expert") }
        )), include: { $0["workoutPlan"] == "yes" }),
        QuizStep("workoutDays", .habits, .choice(QuizQuestion(
            id: "workoutDays", layout: .multi,
            lead: { "Based on your profile, \(recommendedDays($0)) days a week will work best!" },
            title: { _ in "Which days are you willing to work out?" },
            options: { _ in QuizOption.list("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday") }
        )), include: { $0["workoutPlan"] == "yes" }),
        QuizStep("science", nil, .science),
        QuizStep("prediction4", nil, .prediction(update: 3)),
    ]

    // MARK: Your needs

    private static let needs: [QuizStep] = [
        QuizStep("learning", .needs, .choice(QuizQuestion(
            id: "learning", layout: .multi,
            title: { _ in "What would you like to learn about?" },
            options: { _ in QuizOption.list("Nutrition", "Building habits", "Managing stress", "Staying motivated", "Changing behaviour", "Sleep", "Other") }
        ))),
        QuizStep("perfect", .needs, .choice(QuizQuestion(
            id: "perfect", layout: .multi,
            lead: { _ in "\(app) shapes itself around you." },
            title: { _ in "What would your perfect plan include?" },
            options: { _ in QuizOption.list("Healthy, tasty recipes", "Quick food logging", "A water challenge", "Workout routines",
                                  "Calorie and macro tracking", "Intermittent fasting", "Daily coaching tips") }
        ))),
        QuizStep("factor", .needs, .choice(QuizQuestion(
            id: "factor",
            title: { _ in "For your plan to work, what matters most to you?" },
            options: { _ in QuizOption.list("Seeing fast results", "Being able to eat everything", "Easy to follow", "Other") }
        ))),
        QuizStep("success", .needs, .choice(QuizQuestion(
            id: "success",
            title: { _ in "What would success look like in 2 weeks?" },
            options: { _ in QuizOption.list("Feeling more energised", "Seeing the scale move", "Feeling better about myself",
                                  "Keeping up with my family", "Doing better at a sport", "Other") }
        ))),
    ]

    private static let closing: [QuizStep] = [
        QuizStep("program", nil, .program),
        QuizStep("guarantee", nil, .guarantee, include: { _ in PaywallConfig.showsGuarantee }),
    ]

    /// Workout days suggested on the days question: more for faster paces and fitter people.
    static func recommendedDays(_ answers: QuizAnswers) -> Int {
        switch answers["fitness"] {
        case "advanced", "expert": 4
        case "beginner": answers.pace == 2 ? 3 : 2
        default: 3
        }
    }
}
