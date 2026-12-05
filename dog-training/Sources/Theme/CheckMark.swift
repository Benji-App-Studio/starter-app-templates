import SwiftUI

/// The check at the end of a choice row: an empty ring, or filled with a tick when selected.
/// Multi-choice rows use a rounded square so the two kinds read differently.
struct CheckMark: View {
    let isOn: Bool
    var isSquare = false

    private var radius: CGFloat { isSquare ? Theme.Size.check / 4 : Theme.Size.check / 2 }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: radius)
                .stroke(isOn ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.selected)
            RoundedRectangle(cornerRadius: radius)
                .fill(Theme.accent)
                .opacity(isOn ? 1 : 0)
            Image(systemName: "checkmark")
                .font(.system(size: Theme.Size.check / 2, weight: .bold))
                .foregroundStyle(Theme.onAccent)
                .opacity(isOn ? 1 : 0)
        }
        .frame(width: Theme.Size.check, height: Theme.Size.check)
        .animation(Motion.quick, value: isOn)
        .accessibilityHidden(true)
    }
}
