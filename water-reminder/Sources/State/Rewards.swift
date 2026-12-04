import Foundation
import Observation

/// The playful side of the app, kept in UserDefaults: characters collected, the active one, the
/// running challenge and the tips already read. Drinks live in SwiftData.
@Observable
final class Rewards {
    private(set) var collected: [String] { didSet { defaults.set(collected, forKey: Keys.collected) } }
    var activeCritterID: String { didSet { defaults.set(activeCritterID, forKey: Keys.active) } }
    /// The day a character was last collected; one a day.
    private(set) var lastCollectDay: String? { didSet { defaults.set(lastCollectDay, forKey: Keys.lastCollect) } }
    private(set) var challengeID: String? { didSet { defaults.set(challengeID, forKey: Keys.challenge) } }
    private(set) var challengeStart: String? { didSet { defaults.set(challengeStart, forKey: Keys.challengeStart) } }
    private(set) var finishedChallenges: [String] { didSet { defaults.set(finishedChallenges, forKey: Keys.finished) } }
    private(set) var readTips: [String] { didSet { defaults.set(readTips, forKey: Keys.readTips) } }
    /// The last day the goal celebration played, so it plays once a day.
    var celebratedDay: String? { didSet { defaults.set(celebratedDay, forKey: Keys.celebrated) } }
    var askedForRating: Bool { didSet { defaults.set(askedForRating, forKey: Keys.rating) } }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        collected = defaults.stringArray(forKey: Keys.collected) ?? [CritterCatalog.starterID]
        activeCritterID = defaults.string(forKey: Keys.active) ?? CritterCatalog.starterID
        lastCollectDay = defaults.string(forKey: Keys.lastCollect)
        challengeID = defaults.string(forKey: Keys.challenge)
        challengeStart = defaults.string(forKey: Keys.challengeStart)
        finishedChallenges = defaults.stringArray(forKey: Keys.finished) ?? []
        readTips = defaults.stringArray(forKey: Keys.readTips) ?? []
        celebratedDay = defaults.string(forKey: Keys.celebrated)
        askedForRating = defaults.bool(forKey: Keys.rating)
    }

    var activeCritter: Critter { CritterCatalog.critter(activeCritterID) }
    var activeChallenge: Challenge? { challengeID.flatMap(ChallengeCatalog.challenge) }

    // MARK: Characters

    /// The next daily character waiting to be collected, or nil when all are collected.
    var nextDaily: Critter? {
        CritterCatalog.daily.first { !collected.contains($0.id) }
    }

    func isCollected(_ critter: Critter) -> Bool { collected.contains(critter.id) }

    func canCollect(today: String, goalMet: Bool) -> Bool {
        goalMet && lastCollectDay != today && nextDaily != nil
    }

    /// Collects the next daily character and makes it the active one.
    @discardableResult
    func collectNext(today: String) -> Critter? {
        guard let critter = nextDaily else { return nil }
        collected.append(critter.id)
        lastCollectDay = today
        activeCritterID = critter.id
        return critter
    }

    var dailyCollectedCount: Int { CritterCatalog.daily.filter { collected.contains($0.id) }.count }
    var challengeCollectedCount: Int { CritterCatalog.challenge.filter { collected.contains($0.id) }.count }

    // MARK: Challenges

    func start(_ challenge: Challenge, today: String) {
        challengeID = challenge.id
        challengeStart = today
        activeCritterID = challenge.critterID
    }

    func giveUpChallenge() {
        challengeID = nil
        challengeStart = nil
        if !collected.contains(activeCritterID) { activeCritterID = CritterCatalog.starterID }
    }

    func finishChallenge() {
        guard let challenge = activeChallenge else { return }
        if !collected.contains(challenge.critterID) { collected.append(challenge.critterID) }
        if !finishedChallenges.contains(challenge.id) { finishedChallenges.append(challenge.id) }
        challengeID = nil
        challengeStart = nil
    }

    func isFinished(_ challenge: Challenge) -> Bool { finishedChallenges.contains(challenge.id) }

    // MARK: Tips

    func isRead(_ tip: Tip) -> Bool { readTips.contains(tip.id) }

    func markRead(_ tip: Tip) {
        if !readTips.contains(tip.id) { readTips.append(tip.id) }
    }

    // MARK: Reset

    /// Loads a believable collection for screenshots and QA.
    func loadSample(today: String) {
        collected = Array(CritterCatalog.daily.prefix(6).map(\.id)) + ["fox"]
        finishedChallenges = ["fizz-free"]
        activeCritterID = "rooster"
        challengeID = "early-bird"
        challengeStart = DayKey.adding(-1, to: today)
        lastCollectDay = DayKey.adding(-1, to: today)
        readTips = Array(TipCatalog.all.prefix(5).map(\.id))
    }

    func reset() {
        collected = [CritterCatalog.starterID]
        activeCritterID = CritterCatalog.starterID
        lastCollectDay = nil
        challengeID = nil
        challengeStart = nil
        finishedChallenges = []
        readTips = []
        celebratedDay = nil
        askedForRating = false
    }

    private enum Keys {
        static let collected = "rewards.collected"
        static let active = "rewards.active"
        static let lastCollect = "rewards.lastCollect"
        static let challenge = "rewards.challenge"
        static let challengeStart = "rewards.challengeStart"
        static let finished = "rewards.finished"
        static let readTips = "rewards.readTips"
        static let celebrated = "rewards.celebrated"
        static let rating = "rewards.rating"
    }
}
