import Foundation

/// Builds the list of lines the feed pages through, from the chosen topic and the profile.
/// Pure: the same inputs and the same day give the same order.
enum FeedBuilder {
    static func items(
        state: FeedState,
        profile: Profile,
        entitled: Bool,
        favorites: [Favorite],
        own: [OwnAffirmation],
        day: Int
    ) -> [FeedItem] {
        var generator = SeededGenerator(seed: UInt64(day) &* 31 &+ SeededGenerator.hash(state.selection))
        let muted = state.mutedWords.map { $0.lowercased() }
        func allowed(_ text: String) -> Bool {
            let lowered = text.lowercased()
            return !muted.contains { lowered.contains($0) }
        }
        let ownItems = own.map { FeedItem(id: $0.affirmationID, text: $0.text) }.filter { allowed($0.text) }
        let favoriteItems = favorites.map { FeedItem(id: $0.affirmationID, text: $0.text) }.filter { allowed($0.text) }

        func render(_ lines: [Affirmation]) -> [FeedItem] {
            lines.filter { eligible($0, profile: profile) }
                .map { FeedItem(id: $0.id, text: $0.rendered(name: profile.trimmedName)) }
                .filter { allowed($0.text) }
        }

        switch state.selection {
        case FeedSelection.favorites:
            return favoriteItems
        case FeedSelection.own:
            return ownItems
        case FeedSelection.mix:
            let topics = state.mix.filter { entitled || LibraryCategory.with(id: $0)?.isFree == true }
            return render(topics.flatMap { lines(in: $0, profile: profile) }).shuffled(using: &generator)
        case FeedSelection.general:
            let weights = generalWeights(profile: profile, entitled: entitled)
            var keyed: [(item: FeedItem, key: Double)] = []
            for (topic, weight) in weights {
                for item in render(lines(in: topic, profile: profile)) {
                    keyed.append((item, weightedKey(weight: weight, using: &generator)))
                }
            }
            for item in ownItems {
                keyed.append((item, weightedKey(weight: 3, using: &generator)))
            }
            // Sorting by id first keeps the order repeatable: dictionaries iterate in any order.
            let mixed = keyed.sorted { ($0.key, $0.item.id) > ($1.key, $1.item.id) }.map(\.item)
            return state.feedSetUp ? weave(favoriteItems, into: mixed) : mixed
        default:
            return render(lines(in: state.selection, profile: profile)).shuffled(using: &generator)
        }
    }

    /// The topics behind General and how strongly each one is drawn, from the onboarding answers.
    /// Free accounts draw from the eight free topics only.
    static func generalWeights(profile: Profile, entitled: Bool) -> [String: Double] {
        var weights: [String: Double] = [:]
        func add(_ topics: [String], _ weight: Double) {
            for topic in topics { weights[topic, default: 0] += weight }
        }
        add(["self-love", "positive-thinking", "gratitude", "happiness"], 1)
        add(profile.topics, 3)

        switch profile.mood {
        case "bad", "terrible": add(["hard-days", "stress-anxiety", "rest"], 2)
        case "awesome", "good": add(["happiness", "gratitude"], 1)
        default: break
        }
        let reasonTopics: [String: [String]] = [
            "family": ["family"], "health": ["health", "body"], "friends": ["friendship"],
            "love": ["love"], "work": ["work"],
        ]
        for reason in profile.reasons { add(reasonTopics[reason] ?? [], 2) }

        switch profile.relationship {
        case "happy": add(["love"], 2)
        case "complicated": add(["love", "acceptance"], 1)
        case "open": add(["single", "confidence"], 2)
        case "breakup": add(["heartbreak", "letting-go"], 2)
        case "single": add(["single"], 2)
        default: break
        }
        switch profile.belief {
        case "yes": add(["faith", "spiritual"], 2)
        case "spiritual": add(["spiritual"], 2)
        default: break
        }
        if profile.zodiac != nil { add(["zodiac"], 2) }

        let practiceTopics: [String: [String]] = [
            "therapy": ["acceptance"], "nature": ["morning"], "meditation": ["stress-anxiety", "spiritual"],
            "community": ["friendship"], "exercise": ["health"], "journaling": ["growth"],
        ]
        for practice in profile.practices { add(practiceTopics[practice] ?? [], 1) }
        if !profile.accepting.isEmpty { add(["acceptance"], 2) }
        if profile.accepting.contains("past") { add(["letting-go"], 1) }
        let achieveTopics: [String: [String]] = [
            "confident": ["confidence"], "growth": ["growth", "goals"], "present": ["happiness", "gratitude"],
            "love-myself": ["self-love"], "mindset": ["positive-thinking"], "mental-health": ["stress-anxiety", "rest"],
        ]
        for goal in profile.achieve { add(achieveTopics[goal] ?? [], 2) }

        // Answers that rule a topic out.
        var excluded: Set<String> = []
        if profile.relationship == "none" { excluded.formUnion(["love", "single", "heartbreak"]) }
        if profile.age == "13-17" { excluded.formUnion(["love", "single", "heartbreak", "work", "abundance"]) }
        if profile.belief == "no" { excluded.formUnion(["faith"]) }
        for topic in excluded { weights[topic] = nil }

        if !entitled {
            weights = weights.filter { LibraryCategory.with(id: $0.key)?.isFree == true }
        }
        if weights.isEmpty { weights = ["self-love": 1, "positive-thinking": 1] }
        return weights
    }

    /// The lines of one topic. "Your sign" narrows to the person's sign once they have picked one.
    private static func lines(in topic: String, profile: Profile) -> [Affirmation] {
        let lines = AffirmationLibrary.lines(in: topic)
        guard topic == "zodiac", let sign = profile.zodiac else { return lines }
        return lines.filter { $0.sign == sign }
    }

    private static func eligible(_ line: Affirmation, profile: Profile) -> Bool {
        if line.needsName && !profile.hasName { return false }
        if let audience = line.audience, audience != profile.gender { return false }
        return true
    }

    /// Efraimidis–Spirakis: sort by u^(1/w) and heavier topics come up sooner and more often.
    private static func weightedKey(weight: Double, using generator: inout SeededGenerator) -> Double {
        let unit = Double.random(in: 0.000_001..<1, using: &generator)
        return pow(unit, 1 / max(weight, 0.1))
    }

    /// Once the feed is set up, a favorite returns every eighth card.
    private static func weave(_ favorites: [FeedItem], into items: [FeedItem]) -> [FeedItem] {
        guard !favorites.isEmpty else { return items }
        var result: [FeedItem] = []
        var next = 0
        for (index, item) in items.enumerated() {
            if index > 0 && index.isMultiple(of: 8) {
                result.append(favorites[next % favorites.count])
                next += 1
            }
            result.append(item)
        }
        var seen: Set<String> = []
        return result.filter { seen.insert($0.id).inserted }
    }
}
