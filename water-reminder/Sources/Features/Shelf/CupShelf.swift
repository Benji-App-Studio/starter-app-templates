import SwiftUI

/// The tab bar's accessory: a row of cups to pour with one tap. After a pour or a removal it turns
/// into a short confirmation with Undo for a few seconds, then the cups come back.
struct CupShelf: View {
    let unit: VolumeUnit
    let change: DrinkChange?
    let onPour: (Int) -> Void
    let onCustom: () -> Void
    let onUndo: () -> Void
    let onDismiss: (DrinkChange.ID) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if let change {
                ShelfConfirmation(change: change, unit: unit, onUndo: onUndo) { onDismiss(change.id) }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            } else {
                CupRow(unit: unit, onPour: onPour, onCustom: onCustom)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(Motion.step, value: change?.id)
        .task(id: change?.id) {
            guard let id = change?.id else { return }
            try? await Task.sleep(for: Motion.confirmation)
            guard !Task.isCancelled else { return }
            onDismiss(id)
        }
    }
}
