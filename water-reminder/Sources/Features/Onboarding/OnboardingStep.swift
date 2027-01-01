import Foundation

/// The pages of the first start, in order. Each answer lets some water in.
enum OnboardingStep: Int, CaseIterable {
    case welcome, units, who, weight, movement, weather, doctor, hours, plan, firstDrink, reminders

    /// Where the page is kept, so a start that was broken off goes on at the same place.
    static let key = "onboarding.step"

    var title: String {
        switch self {
        case .welcome: "Your phone is the glass"
        case .units: "How do you count?"
        case .who: "Who drinks from this glass?"
        case .weight: "What do you weigh?"
        case .movement: "How much do you move?"
        case .weather: "What is it like outside?"
        case .doctor: "Did a doctor tell you how much to drink?"
        case .hours: "When does your day start and end?"
        case .plan: "Your glass"
        case .firstDrink: "Pour your first glass"
        case .reminders: "A word when you forget"
        }
    }

    var note: String {
        switch self {
        case .welcome: "Every drink you log is poured in, and the water on your screen rises. When it reaches the top, you had enough for the day."
        case .units: "You can change this later."
        case .who: "A body that feeds two needs more."
        case .weight: "A larger body needs more water."
        case .movement: "Think of a usual day."
        case .weather: "Heat can add two glasses to your day."
        case .doctor: "With a heart or kidney illness the right amount can be less."
        case .hours: "Your water is spread between the two. Nothing wakes you up."
        case .plan, .firstDrink, .reminders: ""
        }
    }

    /// The questions, for the height of the water.
    static let questions: [OnboardingStep] = [.units, .who, .weight, .movement, .weather, .doctor, .hours]
}
