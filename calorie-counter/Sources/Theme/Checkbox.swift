import SwiftUI

/// The rounded square on multi-select cards; a green tick when on. The consent box is bigger and
/// fills green, so agreeing reads as a clear yes.
struct Checkbox: View {
    let isOn: Bool
    var size: CGFloat = Theme.Size.checkbox
    var filled = false

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.28)
            .fill(filled && isOn ? Theme.tick : Theme.surface)
            .strokeBorder(isOn ? Color.clear : Theme.hairline, lineWidth: 1.5)
            .frame(width: size, height: size)
            .overlay {
                if isOn {
                    Image(systemName: "checkmark")
                        .font(.system(size: size * 0.6, weight: .bold))
                        .foregroundStyle(filled ? .white : Theme.tick)
                        .transition(.scale(scale: 0.6).combined(with: .opacity))
                }
            }
            .animation(Motion.quick, value: isOn)
            .accessibilityHidden(true)
    }
}
