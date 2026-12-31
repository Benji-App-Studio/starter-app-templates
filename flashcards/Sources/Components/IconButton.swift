import SwiftUI

/// A round control in a page header.
struct IconButton: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .labelStyle(.iconOnly)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .background(Theme.surface, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
    }
}
