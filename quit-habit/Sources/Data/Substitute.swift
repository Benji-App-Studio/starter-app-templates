import Foundation
import SwiftData

/// A substitute the person uses, tracked so its cost comes off the money saved.
@Model
final class Substitute {
    var createdAt: Date
    var kind: String
    var strength: String
    var perPack: Int
    var packCost: Double
    var perDay: Int
    var name: String

    init(createdAt: Date = .now, kind: SubstituteKind, strength: String, perPack: Int, packCost: Double, perDay: Int, name: String) {
        self.createdAt = createdAt
        self.kind = kind.rawValue
        self.strength = strength
        self.perPack = perPack
        self.packCost = packCost
        self.perDay = perDay
        self.name = name
    }

    var kindValue: SubstituteKind { SubstituteKind(rawValue: kind) ?? .gum }

    var costPerDay: Double { perPack > 0 ? packCost / Double(perPack) * Double(perDay) : 0 }

    /// What it has cost since it was added, or since `start` when that is later.
    func spent(since start: Date = .distantPast, until now: Date) -> Double {
        max(0, now.timeIntervalSince(max(createdAt, start)) / 86_400) * costPerDay
    }
}
