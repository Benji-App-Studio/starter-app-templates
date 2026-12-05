import SwiftUI

struct HeaderIconButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: 40, height: 40)
                .background(Theme.surface, in: .circle)
                .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
