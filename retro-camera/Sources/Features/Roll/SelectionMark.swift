import SwiftUI

struct SelectionMark: View {
    let isOn: Bool

    var body: some View {
        Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
            .font(.title3)
            .symbolRenderingMode(.palette)
            .foregroundStyle(.white, isOn ? Theme.accent : .black.opacity(0.25))
            .contentTransition(.symbolEffect(.replace))
            .shadow(color: .black.opacity(0.3), radius: 2)
            .accessibilityHidden(true)
    }
}
