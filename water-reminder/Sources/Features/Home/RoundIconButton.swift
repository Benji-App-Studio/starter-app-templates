import SwiftUI

/// A round icon button in the page's corners: settings, back, more.
struct RoundIconButton: View {
    let systemImage: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.iconButton, height: Theme.Size.iconButton)
                .background(Theme.surface, in: .circle)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
