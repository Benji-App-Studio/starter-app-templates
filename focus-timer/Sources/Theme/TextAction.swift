import SwiftUI

/// A text button (with an optional symbol) for quiet actions: Try again, Undo, Set the dial, the
/// paywall links. The 44 pt target is on the label itself, so the whole area takes the tap.
struct TextAction: View {
    let title: String
    var systemImage: String?
    var tint = Theme.accent
    var font = Theme.Typeface.headline
    var minWidth = Theme.Size.hit
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if let systemImage {
                    Label(title, systemImage: systemImage)
                } else {
                    Text(title)
                }
            }
            .font(font)
            .foregroundStyle(tint)
            .frame(minWidth: minWidth, minHeight: Theme.Size.hit)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
