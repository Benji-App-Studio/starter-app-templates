import SwiftUI

/// The rounded square on multi-select cards; a green tick when on.
struct Checkbox: View {
    let isOn: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Theme.surface)
            .strokeBorder(isOn ? Color.clear : Theme.hairline, lineWidth: 1.5)
            .frame(width: Theme.Size.checkbox, height: Theme.Size.checkbox)
            .overlay {
                if isOn {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.tick)
                        .transition(.scale(scale: 0.6).combined(with: .opacity))
                }
            }
            .animation(Motion.quick, value: isOn)
            .accessibilityHidden(true)
    }
}
