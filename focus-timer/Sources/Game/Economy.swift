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
    /// The one-tap lengths under the timer.
    static let presets = [15, 25, 45, 60, 90]
    /// With "keep baking" on, the oven stays on this many minutes past the end at most.
    static let extraLimit = 60
    /// Sessions of at least `headsUpFrom` minutes send an alert this many minutes before the end.
    static let headsUp = 2
    static let headsUpFrom = 10
    /// Seconds after starting in which a session can be taken back without burning.
    static let cancelWindow = 10
    /// In strict focus, leaving the app for longer than this burns the batch. Locking the screen is fine.
    static let strictGrace: Duration = .seconds(10)
    /// The present in a new bakery: enough for a first piece of furniture.
    static let welcomeGift = Reward(cookies: 60, pies: 0)

    /// Seconds in a minute. Debug builds can bake a minute in a second, from Settings.
    static var minute: TimeInterval {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: fastOvenKey) { return 1 }
        #endif
        return 60
    }

    #if DEBUG
    static let fastOvenKey = "debug.fastOven"
    #endif

    static func reward(minutes: Int, pro: Bool) -> Reward {
        let cookies = minutes * cookiesPerMinute * (pro ? proMultiplier : 1)
        let pies = pro ? minutes / minutesPerPie : 0
        return Reward(cookies: cookies, pies: pies)
    }
}
