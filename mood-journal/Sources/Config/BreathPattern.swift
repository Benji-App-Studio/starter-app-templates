import Foundation

/// One way to breathe: its phases in order, repeated for the whole session.
struct BreathPattern: Identifiable {
    let id: String
    let title: String
    let caption: String
    let phases: [BreathPhase]

    var cycle: Int { phases.map(\.seconds).reduce(0, +) }

    func breaths(minutes: Int) -> Int { max(1, Int((Double(minutes * 60) / Double(cycle)).rounded())) }
}
