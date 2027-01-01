import Foundation

/// What a person wanted when the price page opened. The page names it, so the reason is never a guess.
enum ProFeature: String, Identifiable {
    case everything, moreHabits, quitHabits, monthReport, yearReport, race, moodChart

    var id: String { rawValue }

    /// The title of the price page.
    var title: String {
        switch self {
        case .everything: "Room for every habit"
        case .moreHabits: "Put a fourth habit on the press"
        case .quitHabits: "Print the days you go without"
        case .monthReport: "See the whole month"
        case .yearReport: "See the whole year"
        case .race: "Meet your best week"
        case .moodChart: "See how your moods move"
        }
    }

    /// The line under it: what this one thing does.
    var message: String {
        switch self {
        case .everything: "\(AppConfig.name) Pro takes the limit off and opens the long views."
        case .moreHabits: "The free plan holds \(PaywallConfig.freeHabitLimit) habits. Pro has no limit."
        case .quitHabits: "Set the most you allow yourself in a day. Every day you stay under it is a day of ink."
        case .monthReport: "Every habit in one month, with how much of it you did."
        case .yearReport: "Every habit over twelve months, one dot for each day."
        case .race: "This week next to your last week and your best one."
        case .moodChart: "A line through your week or month, and how often each mood came by."
        }
    }
}
