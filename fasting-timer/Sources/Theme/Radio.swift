import SwiftUI

/// A round radio: an empty ring, or a ring with an accent dot when chosen.
struct Radio: View {
    let isOn: Bool

    var body: some View {
        ZStack {
            Circle().strokeBorder(isOn ? Theme.accent : Theme.muted.opacity(0.5), lineWidth: Theme.Stroke.selected)
            Circle().fill(Theme.accent).padding(Theme.Size.check / 4).opacity(isOn ? 1 : 0)
        }
        .frame(width: Theme.Size.check - 2, height: Theme.Size.check - 2)
        .animation(Motion.quick, value: isOn)
        .accessibilityHidden(true)
    }
}
