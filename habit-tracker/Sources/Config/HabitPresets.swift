import Foundation

/// Every preset, by category. Icon names match `HabitIcons` in the asset catalog.
enum HabitPresets {
    /// Every preset once.
    static let all: [HabitPreset] = starters + health + sports + life + time + quit

    static func presets(_ category: HabitCategory) -> [HabitPreset] {
        switch category {
        case .starters: starters
        case .health: health
        case .sports: sports
        case .life: life
        case .time: time
        case .quit: quit
        }
    }

    /// Every icon a custom habit can use, in picker order.
    static let icons = [
        "habit-water", "habit-apple", "habit-broccoli", "habit-salad", "habit-strawberry", "habit-pill",
        "habit-toothbrush", "habit-moon", "habit-sun", "habit-alarm", "habit-heart", "habit-brain",
        "habit-shoe", "habit-dumbbell", "habit-yogamat", "habit-bike", "habit-goggles", "habit-footprints",
        "habit-band", "habit-lotus", "habit-book", "habit-notebook", "habit-language", "habit-laptop",
        "habit-palette", "habit-guitar", "habit-headphones", "habit-camera", "habit-pot", "habit-broom",
        "habit-wateringcan", "habit-plant", "habit-piggy", "habit-gift", "habit-trophy", "habit-phone",
        "habit-nocoffee", "habit-nosmoking", "habit-noalcohol", "habit-nosugar",
    ]

    static let starters: [HabitPreset] = [
        HabitPreset(name: "Drink water", icon: "habit-water", color: .sky, goal: 8, unit: "glasses"),
        HabitPreset(name: "Eat fruit", icon: "habit-apple", color: .coral, goal: 2, unit: "pieces"),
        HabitPreset(name: "Read", icon: "habit-book", color: .butter, goal: 20, unit: "pages", time: .evening),
        HabitPreset(name: "Walk", icon: "habit-footprints", color: .mint, goal: 6000, unit: "steps"),
        HabitPreset(name: "Meditate", icon: "habit-lotus", color: .lavender, goal: 10, unit: "min", time: .morning),
        HabitPreset(name: "Go to bed early", icon: "habit-moon", color: .lavender, time: .evening),
        HabitPreset(name: "Journal", icon: "habit-notebook", color: .peach, time: .evening),
    ]
    static let health: [HabitPreset] = [
        HabitPreset(name: "Drink water", icon: "habit-water", color: .sky, goal: 8, unit: "glasses"),
        HabitPreset(name: "Eat vegetables", icon: "habit-broccoli", color: .mint, goal: 3, unit: "servings"),
        HabitPreset(name: "Take vitamins", icon: "habit-pill", color: .rose, time: .morning),
        HabitPreset(name: "Brush and floss", icon: "habit-toothbrush", color: .teal, goal: 2, unit: "times"),
        HabitPreset(name: "Wake up early", icon: "habit-alarm", color: .butter, time: .morning),
        HabitPreset(name: "Get some sun", icon: "habit-sun", color: .peach, goal: 15, unit: "min"),
        HabitPreset(name: "Eat a salad", icon: "habit-salad", color: .mint, time: .afternoon),
    ]
    static let sports: [HabitPreset] = [
        HabitPreset(name: "Run", icon: "habit-shoe", color: .coral, goal: 3, unit: "km"),
        HabitPreset(name: "Work out", icon: "habit-dumbbell", color: .peach, goal: 30, unit: "min"),
        HabitPreset(name: "Yoga", icon: "habit-yogamat", color: .lavender, goal: 20, unit: "min", time: .morning),
        HabitPreset(name: "Cycle", icon: "habit-bike", color: .teal, goal: 5, unit: "km"),
        HabitPreset(name: "Swim", icon: "habit-goggles", color: .sky, goal: 20, unit: "laps"),
        HabitPreset(name: "Stretch", icon: "habit-band", color: .rose, goal: 10, unit: "min"),
    ]
    static let life: [HabitPreset] = [
        HabitPreset(name: "Tidy up", icon: "habit-broom", color: .butter, goal: 15, unit: "min"),
        HabitPreset(name: "Water the plants", icon: "habit-wateringcan", color: .mint),
        HabitPreset(name: "Cook at home", icon: "habit-pot", color: .peach, time: .evening),
        HabitPreset(name: "Save money", icon: "habit-piggy", color: .rose),
        HabitPreset(name: "Call family", icon: "habit-phone", color: .sky),
        HabitPreset(name: "Do something kind", icon: "habit-gift", color: .coral),
    ]
    static let time: [HabitPreset] = [
        HabitPreset(name: "Learn a language", icon: "habit-language", color: .teal, goal: 15, unit: "min"),
        HabitPreset(name: "Practice guitar", icon: "habit-guitar", color: .peach, goal: 20, unit: "min"),
        HabitPreset(name: "Draw", icon: "habit-palette", color: .lavender, goal: 15, unit: "min"),
        HabitPreset(name: "Deep work", icon: "habit-laptop", color: .sky, goal: 2, unit: "hours", time: .morning),
        HabitPreset(name: "Listen to a podcast", icon: "habit-headphones", color: .rose),
        HabitPreset(name: "Take a photo", icon: "habit-camera", color: .butter),
    ]
    static let quit: [HabitPreset] = [
        HabitPreset(name: "Less caffeine", icon: "habit-nocoffee", color: .peach, kind: .quit, goal: 1, unit: "cups"),
        HabitPreset(name: "No smoking", icon: "habit-nosmoking", color: .teal, kind: .quit, goal: 0, unit: "cigarettes"),
        HabitPreset(name: "No alcohol", icon: "habit-noalcohol", color: .lavender, kind: .quit, goal: 0, unit: "drinks"),
        HabitPreset(name: "Less sugar", icon: "habit-nosugar", color: .rose, kind: .quit, goal: 1, unit: "treats"),
        HabitPreset(name: "Less screen time", icon: "habit-phone", color: .sky, kind: .quit, goal: 2, unit: "hours"),
    ]
}
