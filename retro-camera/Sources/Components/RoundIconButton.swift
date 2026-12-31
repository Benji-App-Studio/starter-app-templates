import SwiftUI

/// A round button for the tab mastheads (menu, favourites, import): a 36 pt raised disc inside a
/// 44 pt target.
struct RoundIconButton: View {
    let title: String
    let symbol: String
    var isOn = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(isOn ? Theme.accent : Theme.ink)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: 36, height: 36)
                .background {
                    Circle()
                        .fill(Theme.surface)
                        .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
                }
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
