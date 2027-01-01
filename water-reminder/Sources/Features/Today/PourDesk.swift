import Observation
import SwiftData
import SwiftUI

/// Pours a drink: the stream falls, and when it meets the water the drink is saved and the number moves.
/// Keeps the last one, so it can be taken back.
@Observable
final class PourDesk {
    private(set) var last: Drink?
    /// Goes up when a stream meets the water, for the tap in the hand.
    private(set) var landings = 0
    @ObservationIgnored private var hide: Task<Void, Never>?

    func pour(_ beverage: Beverage, ml: Int, goalMl: Int, water: WaterBody, log: DrinkLog, context: ModelContext, after wait: Duration = .zero) {
        let day = DayKey.key()
        Task {
            try? await Task.sleep(for: wait)
            water.pour(beverage.hex, share: Double(ml) / Double(goalMl))
            try? await Task.sleep(for: water.isMoving ? Motion.landing : .zero)
            landings += 1
            withAnimation(Motion.amount) {
                keep(log.pour(ml, of: beverage, on: day, goalMl: goalMl, context: context))
            }
        }
    }

    func undo(water: WaterBody, log: DrinkLog, context: ModelContext) {
        guard let drink = last else { return }
        keep(nil)
        water.stir(at: 0.5, by: 340)
        withAnimation(Motion.amount) { log.remove(drink, context: context) }
    }

    /// Call when the drink was changed or deleted somewhere else.
    func forget() { keep(nil) }

    private func keep(_ drink: Drink?) {
        hide?.cancel()
        last = drink
        guard drink != nil else { return }
        hide = Task {
            try? await Task.sleep(for: Motion.messageStays)
            if !Task.isCancelled { last = nil }
        }
    }
}
