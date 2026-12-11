import SwiftUI

/// The round (single choice) or square (several choices) check at the end of an option row.
struct CheckMark: View {
    let isOn: Bool
    var isSquare = false
    @ScaledMetric(relativeTo: .body) private var scaledSize: CGFloat = 24

    /// Grows a little with Dynamic Type, never past 32 pt, and the glyph always fits inside.
    private var size: CGFloat { min(scaledSize, 32) }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: isSquare ? size / 4 : size / 2)
        ZStack {
            shape
                .strokeBorder(isOn ? Theme.accent : Theme.muted.opacity(0.6), lineWidth: Theme.Stroke.selected)
            if isOn {
                shape.fill(Theme.accent)
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.5, weight: .bold))
                    .foregroundStyle(Theme.onAccent)
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
            }
        }
        .frame(width: size, height: size)
        .animation(Motion.quick, value: isOn)
        .accessibilityHidden(true)
    }
}
