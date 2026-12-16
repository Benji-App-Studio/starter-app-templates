import SwiftUI

/// The round white button in screen headers: back, close and "collapse" (chevron down). A 36 pt
/// disc inside a 44 pt tap area, the same on every screen.
struct ChromeButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.chrome, height: Theme.Size.chrome)
                .background(Theme.surface, in: .circle)
                .overlay { Circle().strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline) }
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
