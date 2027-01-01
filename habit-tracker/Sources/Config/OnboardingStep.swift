import Foundation

/// The first run, in order. The raw value is the id of the step and the key of its saved answer.
enum OnboardingStep: String, CaseIterable {
    case welcome, trial, goal, first, days, time, stops, ink, plan, reminder

    var title: String {
        switch self {
        case .welcome: "Your days print a picture"
        case .trial: "Try it: print three days"
        case .goal: "What do you want more of?"
        case .first: "Which habit goes first?"
        case .days: "On which days?"
        case .time: "When does it fit best?"
        case .stops: "What usually stops you?"
        case .ink: "Pick your ink"
        case .plan: "This could be yours"
        case .reminder: "Shall Dot remind you?"
        }
    }

    /// The line under the title. The plan writes its own.
    var message: String {
        switch self {
        case .welcome: "Every day you do your habit, Dot prints one day of ink. \(PrintSheet.length) days make one print for your wall."
        case .trial: "Each tap is one day done."
        case .goal: "Choose one or more."
        case .first: "You can change everything later."
        case .days: "Other days never count as missed."
        case .time: "Today can show one part of the day."
        case .stops: "We set up your habit around it."
        case .ink: "The second ink changes with every new sheet."
        case .plan: ""
        case .reminder: "Only on the days it is due, and never when it is already done."
        }
    }

    var button: String {
        switch self {
        case .welcome: "Show me"
        case .plan: "Looks good"
        case .reminder: "Allow notifications"
        default: "Continue"
        }
    }
}
