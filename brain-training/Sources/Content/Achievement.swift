import SwiftUI

/// Twelve badges earned on this device. Game Center is not used; see the README.
enum Achievement: String, CaseIterable, Identifiable, Sendable {
    case firstGame, tenGames, fiftyGames, firstWorkout, streakThree, streakSeven
    case bigScore, perfectRound, allGames, firstTest, allTests, levelEight

    var id: String { rawValue }

    var title: String {
        switch self {
        case .firstGame: "First steps"
        case .tenGames: "Warming up"
        case .fiftyGames: "Brain athlete"
        case .firstWorkout: "Workout done"
        case .streakThree: "On a roll"
        case .streakSeven: "Week of wits"
        case .bigScore: "Four figures"
        case .perfectRound: "Flawless"
        case .allGames: "Explorer"
        case .firstTest: "Know thyself"
        case .allTests: "Full check-up"
        case .levelEight: "High flyer"
        }
    }

    var detail: String {
        switch self {
        case .firstGame: "Finish your first game."
        case .tenGames: "Finish 10 games."
        case .fiftyGames: "Finish 50 games."
        case .firstWorkout: "Complete a daily workout."
        case .streakThree: "Complete workouts 3 days in a row."
        case .streakSeven: "Complete workouts 7 days in a row."
        case .bigScore: "Score 1,000 or more in any game."
        case .perfectRound: "Get 10 or more right with no mistakes in one game."
        case .allGames: "Play all six games."
        case .firstTest: "Complete a self-check."
        case .allTests: "Complete every self-check."
        case .levelEight: "Reach level 8 in any game."
        }
    }

    var symbol: String {
        switch self {
        case .firstGame: "flag.fill"
        case .tenGames: "flame.fill"
        case .fiftyGames: "figure.run"
        case .firstWorkout: "checkmark.seal.fill"
        case .streakThree: "calendar"
        case .streakSeven: "calendar.badge.checkmark"
        case .bigScore: "star.fill"
        case .perfectRound: "target"
        case .allGames: "map.fill"
        case .firstTest: "list.clipboard.fill"
        case .allTests: "rosette"
        case .levelEight: "arrow.up.forward"
        }
    }

    var color: Color {
        let colors = SkillCategory.allCases.map(\.color)
        let index = Self.allCases.firstIndex(of: self) ?? 0
        return colors[index % colors.count]
    }
}
