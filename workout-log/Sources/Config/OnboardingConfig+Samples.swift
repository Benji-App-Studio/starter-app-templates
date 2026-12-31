import Foundation

/// Sample numbers drawn in the tour art and the plan page labels. Illustrations only.
extension OnboardingConfig {
    static func tourWeek(_ week: Int) -> String { "Week \(week)" }
    static let tourWeeks = 3
    /// Whose plan the tour shows: a regular in a full gym.
    static var tourProfile: Profile {
        var profile = Profile.defaults
        profile.experience = "intermediate"
        profile.location = "large-gym"
        profile.equipment = equipmentForLocation["large-gym"] ?? []
        profile.daysPerWeek = 4
        return profile
    }
    static let startWorkout = "Start workout"
    static let sampleKcalLeft = 1240
    static let kcalLeft = "kcal left"
    static let sampleRingFill = 0.62
    static let sampleMacroFill = (protein: 0.7, carbs: 0.5, fat: 0.4)
    static let sampleExercise = "Squat"
    static let sampleSet = "80 × 8"
    static let sampleSetCount = 3
    static let kcalUnit = "kcal"
    static let gramUnit = "g"
    static func minutes(_ value: Int) -> String { "\(value) min" }
    static func daysPerWeek(_ value: Int) -> String { value == 1 ? "1 day a week" : "\(value) days a week" }
    static let today = "Today"
    static let todayMeals = "Today's meals"
    static let addMeal = "Add meal"
    static let am = "AM"
    static let pm = "PM"
    static let reminderTimeLabel = "Reminder time"
    static let kgLabel = "kg"
    static let lbsLabel = "lbs"
    static let potentialChartLabel = "Chart: progress builds slowly at first, then climbs toward your goal."
    static let goodHandsChartLabel = "Chart: a steady plan comes down and holds, a quick fix rebounds."
}
