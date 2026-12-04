import Foundation

/// The pinned button's title for each page.
extension OnboardingStep {
    var dockTitle: String {
        switch self {
        case .welcome: OnboardingConfig.getStarted
        case .featureAllInOne, .journeyTwo, .plan: OnboardingConfig.letsGo
        case .intro: OnboardingConfig.soundsGood
        case .lookingGood, .nutritionTrack, .nutritionLog: OnboardingConfig.continueTitle
        case .nutritionRings: OnboardingConfig.gotIt
        default: OnboardingConfig.next
        }
    }
}
