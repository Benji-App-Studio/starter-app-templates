import SwiftUI

/// A round icon button on a surface disc: close, search, more.
struct CircleButton: View {
    let systemImage: String
    let label: String
    var isOn = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(.body, weight: .semibold))
                .foregroundStyle(isOn ? Theme.accent : Theme.ink)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .background(Theme.surface, in: .circle)
                .overlay { Circle().strokeBorder(Theme.hairline) }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
