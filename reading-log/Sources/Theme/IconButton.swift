import SwiftUI

/// A round 44 pt icon button on a surface chip: the library's top bar, back arrows, sheet tools.
struct IconButton: View {
    let systemImage: String
    let label: String
    var filled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(filled ? Theme.surface : Theme.clear, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
