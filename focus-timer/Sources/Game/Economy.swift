import Foundation

/// How focus turns into treats. One place to tune the game.
enum Economy {
    static let cookiesPerMinute = 1
    /// Pro bakes this many times the cookies.
    static let proMultiplier = 3
    /// Pro also bakes one pie for every this many focused minutes.
    static let minutesPerPie = 10
    static let focusRange = 5...120
    static let focusStep = 5
    static let defaultFocus = 25
    static let breakRange = 5...30
    static let breakStep = 5
    static let defaultBreak = 5
    /// In strict focus, leaving the app for longer than this burns the batch. Locking the screen is fine.
    /// Seconds after starting in which a session can be taken back without burning.
    static let cancelWindow = 10
    static let strictGrace: Duration = .seconds(10)

    static func reward(minutes: Int, pro: Bool) -> Reward {
        let cookies = minutes * cookiesPerMinute * (pro ? proMultiplier : 1)
        let pies = pro ? minutes / minutesPerPie : 0
        return Reward(cookies: cookies, pies: pies)
    }
}
