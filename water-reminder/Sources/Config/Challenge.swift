import Foundation

/// A 10-day challenge: meet the goal every day and keep the rule. Finishing it collects its character.
struct Challenge: Identifiable, Sendable {
    let id: String
    let title: String
    let tagline: String
    let critterID: String
    /// 0xRRGGBB for the card and the page header.
    let color: UInt32
    let intro: String
    let benefits: [ChallengeBenefit]
    let rule: ChallengeRule

    var critter: Critter { CritterCatalog.critter(critterID) }
}
