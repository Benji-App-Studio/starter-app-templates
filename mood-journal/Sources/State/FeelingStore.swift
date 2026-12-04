import Observation
import SwiftUI

/// The feeling words offered on a mood card, in the person's order. Starts from `MoodConfig`; words
/// can be added, removed and reordered from the Feelings editor.
@Observable
final class FeelingStore {
    enum Group: String, CaseIterable, Identifiable {
        case positive, negative
        var id: String { rawValue }
        var title: String { self == .positive ? "Positive" : "Negative" }
    }

    private(set) var positive: [String] { didSet { defaults.set(positive, forKey: Keys.positive) } }
    private(set) var negative: [String] { didSet { defaults.set(negative, forKey: Keys.negative) } }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        positive = defaults.stringArray(forKey: Keys.positive) ?? MoodConfig.positiveFeelings
        negative = defaults.stringArray(forKey: Keys.negative) ?? MoodConfig.negativeFeelings
    }

    func words(_ group: Group) -> [String] {
        group == .positive ? positive : negative
    }

    func contains(_ word: String) -> Bool {
        positive.contains(word) || negative.contains(word)
    }

    /// False when the word is empty or already listed.
    @discardableResult
    func add(_ word: String, to group: Group) -> Bool {
        let clean = word.trimmingCharacters(in: .whitespaces).lowercased()
        guard !clean.isEmpty, !contains(clean) else { return false }
        if group == .positive { positive.insert(clean, at: 0) } else { negative.insert(clean, at: 0) }
        return true
    }

    func remove(_ offsets: IndexSet, from group: Group) {
        if group == .positive { positive.remove(atOffsets: offsets) } else { negative.remove(atOffsets: offsets) }
    }

    func move(_ offsets: IndexSet, to index: Int, in group: Group) {
        if group == .positive {
            positive.move(fromOffsets: offsets, toOffset: index)
        } else {
            negative.move(fromOffsets: offsets, toOffset: index)
        }
    }

    func reset() {
        positive = MoodConfig.positiveFeelings
        negative = MoodConfig.negativeFeelings
    }

    private enum Keys {
        static let positive = "feelings.positive"
        static let negative = "feelings.negative"
    }
}
