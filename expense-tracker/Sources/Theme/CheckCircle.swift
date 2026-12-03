import SwiftUI

/// The round check used for single and multiple choice and for "Paid".
struct CheckCircle: View {
    let isOn: Bool
    var color: Color = Theme.accent

    var body: some View {
        Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
            .font(.system(size: 22, weight: .light))
            .foregroundStyle(isOn ? color : Theme.muted)
            .contentTransition(.symbolEffect(.replace))
            .accessibilityHidden(true)
    }
}
