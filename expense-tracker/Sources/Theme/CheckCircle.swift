import SwiftUI

/// The round check used for single and multiple choice and for "Paid". Off is a plain faint ring;
/// on is the ring in colour with a checkmark inside, so the two differ by shape, not colour alone.
struct CheckCircle: View {
    let isOn: Bool
    var color: Color = Theme.accent
    /// Answer cards show a faint check even when off, like a box waiting to be ticked.
    var faintWhenOff = false

    var body: some View {
        Image(systemName: isOn || faintWhenOff ? "checkmark.circle" : "circle")
            .font(.system(size: 22, weight: isOn ? .regular : .light))
            .foregroundStyle(isOn ? color : color.opacity(faintWhenOff ? 0.22 : 0.35))
            .contentTransition(.symbolEffect(.replace))
            .accessibilityHidden(true)
    }
}
