import SwiftUI

/// The mark on a multi-choice row: a small grey dot that grows into an accent check when picked.
struct MultiMark: View {
    let isOn: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(Theme.track)
                .frame(width: Theme.Size.check / 2.2, height: Theme.Size.check / 2.2)
                .opacity(isOn ? 0 : 1)
            Circle()
                .fill(Theme.accent)
                .overlay {
                    Image(systemName: "checkmark")
                        .font(.system(size: Theme.Size.check / 2.2, weight: .bold))
                        .foregroundStyle(Theme.onAccent)
                        .accessibilityHidden(true)
                }
                .scaleEffect(isOn ? 1 : 0.4)
                .opacity(isOn ? 1 : 0)
        }
        .frame(width: Theme.Size.check, height: Theme.Size.check)
        .animation(Motion.quick, value: isOn)
        .accessibilityHidden(true)
    }
}
