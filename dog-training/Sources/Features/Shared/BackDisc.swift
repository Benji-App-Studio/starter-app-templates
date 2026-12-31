import SwiftUI

/// The round "back" beside a reader's main button.
struct BackDisc: View {
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.left")
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.primaryButton, height: Theme.Size.primaryButton)
                .background(Theme.surface, in: .circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
