import Foundation

/// The three section pages. Each shows facts from the answers and the library, never statistics.
enum OnboardingInterstitial: Hashable, Sendable {
    /// After the personality section: how much there is to learn for this dog.
    case goodCompany
    /// After the commands: a curve from the commands known now to the full library.
    case progress
    /// After the goals: what the plan holds.
    case almostReady
}
