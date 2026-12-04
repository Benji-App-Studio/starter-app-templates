import Foundation

/// Everything Home opens as a sheet.
enum HomeSheet: Identifiable, Equatable {
    case addDrink(Beverage)
    case collection
    case tip(Tip)
    case tipsLibrary
    case challenge(Challenge)
    case challengeProgress
    case challengeStarted(Challenge)
    case challengeFinished(Challenge)
    case paywall
    case celebrate
    case rating(Critter)

    var id: String {
        switch self {
        case .addDrink(let beverage): "add-\(beverage.id)"
        case .collection: "collection"
        case .tip(let tip): "tip-\(tip.id)"
        case .tipsLibrary: "tips"
        case .challenge(let challenge): "challenge-\(challenge.id)"
        case .challengeProgress: "challenge-progress"
        case .challengeStarted(let challenge): "started-\(challenge.id)"
        case .challengeFinished(let challenge): "finished-\(challenge.id)"
        case .paywall: "paywall"
        case .celebrate: "celebrate"
        case .rating(let critter): "rating-\(critter.id)"
        }
    }

    static func == (lhs: HomeSheet, rhs: HomeSheet) -> Bool { lhs.id == rhs.id }
}
