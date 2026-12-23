import SwiftUI

/// A big round Yes / No button.
struct RoundAnswer: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                .frame(width: Theme.Size.roundAnswer, height: Theme.Size.roundAnswer)
                .background(isSelected ? Theme.accent : Theme.violetSoft, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
