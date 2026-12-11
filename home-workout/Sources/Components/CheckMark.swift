import SwiftUI

/// The round (single choice) or square (several choices) check at the end of an option row.
struct CheckMark: View {
    let isOn: Bool
    var isSquare = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: isSquare ? 6 : 12)
        ZStack {
            shape
                .strokeBorder(isOn ? Theme.accent : Theme.muted.opacity(0.6), lineWidth: Theme.Stroke.selected)
            if isOn {
                shape.fill(Theme.accent)
                Image(systemName: "checkmark")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Theme.onAccent)
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
            }
        }
        .frame(width: 24, height: 24)
        .animation(Motion.quick, value: isOn)
        .accessibilityHidden(true)
    }
}
