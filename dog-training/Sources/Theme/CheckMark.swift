import SwiftUI

/// The check at the end of a choice: an empty ring, or a filled accent disc with a tick when
/// selected. Multi-choice rows use a rounded square so the two kinds read differently.
struct CheckMark: View {
    let isOn: Bool
    var isSquare = false
    var size: CGFloat = Theme.Size.check

    private var radius: CGFloat { isSquare ? size / 4 : size / 2 }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: radius)
                .strokeBorder(isOn ? Theme.accent : Theme.outline, lineWidth: 1.5)
            RoundedRectangle(cornerRadius: radius)
                .fill(Theme.accent)
                .opacity(isOn ? 1 : 0)
            Image(systemName: "checkmark")
                .font(.system(size: size / 2, weight: .bold))
                .foregroundStyle(Theme.onAccent)
                .opacity(isOn ? 1 : 0)
        }
        .frame(width: size, height: size)
        .animation(Motion.quick, value: isOn)
        .accessibilityHidden(true)
    }
}
