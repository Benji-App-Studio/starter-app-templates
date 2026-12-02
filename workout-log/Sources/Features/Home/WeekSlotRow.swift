import SwiftUI

/// A row of the week table, drawn like a set: its number, the session, its set blocks and a done
/// check. A pending row is the action: tap it to start that routine.
struct WeekSlotRow: View {
    let slot: WeekSlot
    let units: WeightUnit
    /// False while a workout is open, so nothing reads as "start now" next to the resume row.
    let highlightsNext: Bool
    let onStart: (Routine?) -> Void

    var body: some View {
        switch slot.kind {
        case .done(let workout):
            DoneSlot(number: slot.number, workout: workout, isBonus: slot.isBonus, units: units)
        case .pending(let routine):
            Button { onStart(routine) } label: {
                PendingSlot(number: slot.number, routine: routine, isNext: slot.isNext && highlightsNext)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Start \(routine?.name ?? "an empty workout")")
            .accessibilityValue(PendingSlot.detail(routine, isNext: slot.isNext && highlightsNext))
        }
    }
}
