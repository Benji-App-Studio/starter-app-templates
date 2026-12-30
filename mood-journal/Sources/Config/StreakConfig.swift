import Foundation

/// The words on the streak screen, by how many days in a row it is.
enum StreakConfig {
    /// Said right after the person's name.
    static func title(_ days: Int) -> String {
        switch days {
        case ...1: "you've started a streak!"
        case 7: "a whole week in a row!"
        case 14: "two weeks in a row!"
        case 30: "thirty days in a row!"
        case 100: "one hundred days in a row!"
        case 365: "a full year in a row!"
        default: "that's \(days) days in a row!"
        }
    }

    static func message(_ days: Int) -> String {
        switch days {
        case ...1: "Come back tomorrow to make it two. A missed day starts the count again, but your entries always stay."
        case 7, 14, 30, 100, 365: "That is a real habit now. Be proud of the time you gave yourself."
        default: "You showed up for yourself again today."
        }
    }
}
