import Foundation

/// The day's goal as standard glasses: 2,300 ml is about 9 glasses of 250 ml. Every glass holds
/// 250 ml (8 oz) except the last, which holds what is left of the goal (300 ml for 2,300 ml, 150 ml
/// for 2,400 ml), so a glass is full exactly when its 250 ml has been poured and the last one fills
/// exactly at the goal.
struct GlassPlan {
    let totalMl: Int
    let goalMl: Int

    /// How many glasses the goal comes to, at least one: 4 for 1,000 ml, 24 for 6,000 ml.
    var count: Int {
        max(1, Int((Double(goalMl) / Double(Volume.glassMl)).rounded()))
    }

    /// What glass `index` (from 0) holds: a standard glass, or the rest of the goal for the last.
    private func capacity(at index: Int) -> Int {
        index < count - 1 ? Volume.glassMl : max(1, goalMl - (count - 1) * Volume.glassMl)
    }

    /// How full glass `index` (from 0) is, 0 to 1.
    func fill(at index: Int) -> Double {
        let poured = totalMl - index * Volume.glassMl
        return min(1, max(0, Double(poured) / Double(capacity(at: index))))
    }

    /// Glasses that are completely full.
    var fullCount: Int {
        (0..<count).count { fill(at: $0) >= 1 }
    }

    /// The glass the next pour goes into, from 1; nil once the goal is reached.
    var nextNumber: Int? {
        totalMl >= goalMl ? nil : min(count, fullCount + 1)
    }

    var overMl: Int { max(0, totalMl - goalMl) }
}
