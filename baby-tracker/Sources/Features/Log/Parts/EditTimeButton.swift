import SwiftUI

/// The small pencil beside a timer that opens the time wheels. Hidden while that timer runs.
struct EditTimeButton: View {
    let label: String
    let isHidden: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "pencil")
                .font(.title3.weight(.light))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
        .opacity(isHidden ? 0 : 1)
        .disabled(isHidden)
        .accessibilityHidden(isHidden)
    }
}
