import Foundation

/// Everything the four pages open over the water.
enum AppSheet: Identifiable {
    /// A new drink on `day`, or a change of one that is in the book.
    case pour(Beverage, day: String)
    case change(Drink)
    /// Every drink, to log one on `day`.
    case drinks(day: String)
    case myDrinks
    case goal
    case reminders
    case letter(Tip)
    case letters
    case challenge(Challenge)
    case share

    var id: String {
        switch self {
        case .pour(let beverage, let day): "pour-\(beverage.id)-\(day)"
        case .change(let drink): "change-\(drink.loggedAt.timeIntervalSinceReferenceDate)"
        case .drinks(let day): "drinks-\(day)"
        case .myDrinks: "my-drinks"
        case .goal: "goal"
        case .reminders: "reminders"
        case .letter(let tip): "letter-\(tip.id)"
        case .letters: "letters"
        case .challenge(let challenge): "challenge-\(challenge.id)"
        case .share: "share"
        }
    }
}

/// What the person wanted when the plans opened. The page names it.
enum PaywallReason: String {
    case general, drinks, friends, challenges, letters, ownDrinks

    var title: String {
        switch self {
        case .general: "Fill it with more"
        case .drinks: "Every drink counts"
        case .friends: "More friends in the water"
        case .challenges: "Ten days, one friend"
        case .letters: "All the letters"
        case .ownDrinks: "Your own drinks"
        }
    }

    var text: String {
        switch self {
        case .general: "Water, green tea, coffee and juice are free, and so is the glass. Pro adds the rest."
        case .drinks: "Pro has 16 more: milk, soda, smoothies, beer. Each counts by the water in it."
        case .friends: "Four friends are free. With Pro all 20 can come."
        case .challenges: "Ten days without sugar, caffeine or alcohol, or with an early glass. Challenges are part of Pro."
        case .letters: "Three letters a day are free. With Pro you can open all 20 at any time."
        case .ownDrinks: "Make a drink with its own name, cup, size and colour. That is part of Pro."
        }
    }
}
