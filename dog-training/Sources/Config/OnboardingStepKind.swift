import Foundation

enum OnboardingStepKind: Hashable, Sendable {
    case welcome
    /// Girl or Boy as two big tiles.
    case gender
    case single([OnboardingOption])
    /// Pills that wrap, several allowed, with "None of the above" under the button.
    case chips([OnboardingOption])
    /// Rows with check boxes, several allowed, with "None of the above" under the button.
    case multi([OnboardingOption])
    case breed
    case name
    /// A page between questions: Biscuit large, with a few words.
    case interstitial(OnboardingInterstitial)
    case loader
}
