import Foundation

/// Every onboarding page, in order. The view layer decides how each one looks; the copy lives in
/// `OnboardingConfig`. Remove a case to drop a page.
enum OnboardingStep: String, CaseIterable, Hashable, Sendable {
    case welcome
    case featureRanks, featureBody, featurePlan, featureAllInOne
    case hello, intro, name, experience, goal, rightPlace, commit, welcomeSplash
    case attribution, otherApps, goodHands, sex, age, height, weight
    case journeyOne, journeyTwo, avatarMeet, avatarReflect, avatarOwn, avatarPick, lookingGood
    case targetWeight, realistic, pace, blockers, gotYou, diet, potential
    case location, equipment, lastMuscles, duration, frequency, notifications, benefits
    case loader, plan, nutritionTrack, nutritionLog, nutritionRings
}
