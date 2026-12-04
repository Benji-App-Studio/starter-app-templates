import Foundation

/// Habits, training setup, schedule and reminders.
extension OnboardingConfig {
    static let blockers = OnboardingQuestion(
        id: ProfileKey.blockers,
        bubble: "What usually gets in the way of your goals?",
        options: [
            OnboardingOption(id: "consistency", label: "Staying consistent", symbol: "arrow.triangle.2.circlepath"),
            OnboardingOption(id: "eating", label: "Eating habits", symbol: "fork.knife"),
            OnboardingOption(id: "support", label: "No one to train with", symbol: "person.2.fill"),
            OnboardingOption(id: "schedule", label: "A busy schedule", symbol: "clock.fill"),
            OnboardingOption(id: "plan", label: "Not having a plan", symbol: "list.bullet.clipboard.fill"),
        ],
        isMulti: true
    )

    static let gotYouTitle = "Don't worry, we've got you"
    static let gotYouLine = "Log meals in a few taps and see calories and macros add up next to your training."
    static let gotYouTip = OnboardingTip(
        quote: "You don't need a perfect week. You need the next workout.",
        source: "Kip's tip"
    )

    static let diet = OnboardingQuestion(
        id: ProfileKey.diet,
        bubble: "Do you follow a specific diet?",
        options: [
            OnboardingOption(id: "classic", label: "Classic", symbol: "fork.knife"),
            OnboardingOption(id: "vegetarian", label: "Vegetarian", symbol: "carrot.fill"),
            OnboardingOption(id: "pescatarian", label: "Pescatarian", symbol: "fish.fill"),
            OnboardingOption(id: "keto", label: "Keto", symbol: "flame.fill"),
            OnboardingOption(id: "vegan", label: "Vegan", symbol: "leaf.fill"),
            OnboardingOption(id: "paleo", label: "Paleo", symbol: "fossil.shell.fill"),
            OnboardingOption(id: "mediterranean", label: "Mediterranean", symbol: "sun.max.fill"),
        ]
    )

    static func potentialBubble(name: String) -> String { "You have so much potential, \(name)." }
    static let potentialTitle = "Progress over time"
    static let potentialStart = "7 days"
    static let potentialEnd = "30 days"
    static let potentialLead = "It takes work, but"
    static let potentialAccent = "you'll get there."

    static let location = OnboardingQuestion(
        id: ProfileKey.location,
        bubble: "Where do you usually train?",
        options: [
            OnboardingOption(id: "large-gym", label: "Large gym", symbol: "building.2.fill"),
            OnboardingOption(id: "small-gym", label: "Small gym", symbol: "building.fill"),
            OnboardingOption(id: "garage-gym", label: "Garage gym", symbol: "door.garage.closed"),
            OnboardingOption(id: "home", label: "At home", symbol: "house.fill"),
            OnboardingOption(id: "bodyweight", label: "Bodyweight only", symbol: "figure.strengthtraining.functional"),
        ]
    )

    static let equipmentBubble = "Is this your equipment? You can change it later."
    static let equipment: [OnboardingEquipmentGroup] = [
        OnboardingEquipmentGroup(title: "Small weights", options: [
            OnboardingOption(id: "dumbbell", label: "Dumbbells", symbol: "dumbbell.fill"),
            OnboardingOption(id: "kettlebell", label: "Kettlebells", symbol: "scalemass.fill"),
        ]),
        OnboardingEquipmentGroup(title: "Bars and plates", options: [
            OnboardingOption(id: "barbell", label: "Barbell", symbol: "figure.strengthtraining.traditional"),
            OnboardingOption(id: "plates", label: "Weight plates", symbol: "circle.circle.fill"),
            OnboardingOption(id: "ez-bar", label: "EZ bar", symbol: "line.diagonal"),
        ]),
        OnboardingEquipmentGroup(title: "Machines", options: [
            OnboardingOption(id: "cable", label: "Cable station", symbol: "cable.connector"),
            OnboardingOption(id: "rower", label: "Rowing machine", symbol: "figure.rower"),
            OnboardingOption(id: "bike", label: "Exercise bike", symbol: "figure.indoor.cycle"),
            OnboardingOption(id: "stair", label: "Stair machine", symbol: "figure.stair.stepper"),
            OnboardingOption(id: "treadmill", label: "Treadmill", symbol: "figure.run"),
        ]),
        OnboardingEquipmentGroup(title: "Other", options: [
            OnboardingOption(id: "pull-up-bar", label: "Pull-up bar", symbol: "figure.play"),
            OnboardingOption(id: "bands", label: "Resistance bands", symbol: "lasso"),
        ]),
    ]
    /// Equipment ticked for each location before the person adjusts it.
    static let equipmentForLocation: [String: [String]] = [
        "large-gym": ["dumbbell", "kettlebell", "barbell", "plates", "ez-bar", "cable", "rower", "bike", "stair", "treadmill", "pull-up-bar"],
        "small-gym": ["dumbbell", "barbell", "plates", "cable", "treadmill", "pull-up-bar"],
        "garage-gym": ["dumbbell", "barbell", "plates", "pull-up-bar"],
        "home": ["dumbbell", "bands"],
        "bodyweight": [],
    ]

    static let musclesBubble = "Which muscles did you train last?"
    static let muscleLabels: [MuscleGroup: String] = [
        .chest: "Chest", .arms: "Arms", .core: "Abs", .legs: "Legs", .shoulders: "Shoulders", .back: "Back",
    ]
    static let muscleOrder: [MuscleGroup] = [.chest, .arms, .core, .legs, .shoulders, .back]

    static let duration = OnboardingQuestion(
        id: ProfileKey.durationMinutes,
        bubble: "How long is a typical workout for you?",
        options: [
            OnboardingOption(id: "15", label: "15 minutes", trailing: "Short and sharp"),
            OnboardingOption(id: "30", label: "30 minutes", trailing: "Casual"),
            OnboardingOption(id: "45", label: "45 minutes", trailing: "Standard"),
            OnboardingOption(id: "60", label: "60 minutes", trailing: "Serious"),
            OnboardingOption(id: "90", label: "90+ minutes", trailing: "All in"),
        ]
    )

    static let frequencyBubble = "How many days a week do you train?"
    static let perWeek = "Days per week"
    static let specificDays = "Specific days"
    static let frequency: [OnboardingOption] = [
        OnboardingOption(id: "1", label: "1 day a week", trailing: "It's a start"),
        OnboardingOption(id: "2", label: "2 days a week", trailing: "Solid"),
        OnboardingOption(id: "3", label: "3 days a week", trailing: "Good"),
        OnboardingOption(id: "4", label: "4 days a week", trailing: "Great"),
        OnboardingOption(id: "5", label: "5 days a week", trailing: "Strong"),
        OnboardingOption(id: "6", label: "6 days a week", trailing: "Driven"),
        OnboardingOption(id: "7", label: "Every day", trailing: "Unstoppable"),
    ]

    static let notificationsBubble = "Want a preview of your workout on training days?"
    static let notificationTitle = "Today's workout"
    static let notificationTime = "now"
    static let maybeLater = "Maybe later"
    static func remindMe(at time: String) -> String { "Remind me at \(time)" }
    /// Step between minutes on the time wheel.
    static let minuteStep = 5

    static func benefitsBubble(name: String) -> String { "Here's what you can do with \(AppConfig.name), \(name)." }
    static let benefits: [FitnessGoal: [Benefit]] = [
        .buildMuscle: [
            Benefit(symbol: "dumbbell.fill", title: "Build muscle with a plan", detail: "Progress every lift, week by week."),
            Benefit(symbol: "calendar", title: "Build strong habits", detail: "Streaks and quests keep you coming back."),
            Benefit(symbol: "fork.knife", title: "Eat for growth", detail: "Hit your protein with simple logging."),
        ],
        .loseWeight: [
            Benefit(symbol: "list.bullet.clipboard.fill", title: "Lose weight with confidence", detail: "A clear target and a pace you can keep."),
            Benefit(symbol: "dumbbell.fill", title: "Build strong habits", detail: "Train on your days, every week."),
            Benefit(symbol: "fork.knife", title: "Eat well", detail: "Log meals and stay inside your calories."),
        ],
        .consistency: [
            Benefit(symbol: "flame.fill", title: "Keep your streak alive", detail: "Show up and watch the days stack."),
            Benefit(symbol: "bell.fill", title: "Never miss a session", detail: "Previews on your training days."),
            Benefit(symbol: "checkmark.seal.fill", title: "Finish what you start", detail: "Quests reward every workout."),
        ],
        .ranks: [
            Benefit(symbol: "trophy.fill", title: "Climb the ranks", detail: "Every lift is measured against a crest."),
            Benefit(symbol: "figure.strengthtraining.traditional", title: "Find weak spots", detail: "The body map shows what to train next."),
            Benefit(symbol: "chart.line.uptrend.xyaxis", title: "See your gains", detail: "Records and trends for every exercise."),
        ],
        .stronger: [
            Benefit(symbol: "bolt.fill", title: "Get stronger every week", detail: "Beat last time, set by set."),
            Benefit(symbol: "chart.line.uptrend.xyaxis", title: "Track your max", detail: "Estimated one-rep max on every lift."),
            Benefit(symbol: "fork.knife", title: "Fuel your training", detail: "Calories and macros that match your plan."),
        ],
    ]
}

extension OnboardingConfig {
    /// Weekdays (1 = Sunday … 7 = Saturday) a workout preview fires on when only a count was picked.
    static let defaultDays: [Int: [Int]] = [
        1: [2], 2: [2, 5], 3: [2, 4, 6], 4: [2, 3, 5, 6], 5: [2, 3, 4, 5, 6], 6: [2, 3, 4, 5, 6, 7], 7: Array(1...7),
    ]
    static let weekdayNames = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
}
