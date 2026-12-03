import SwiftUI

/// An answer under Dozy's bubble: a full-width outlined capsule on the sky.
struct TourButton: View {
    let title: String
    var isPrimary = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(isPrimary ? Theme.skyTop : Theme.onSky)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                .background(isPrimary ? Theme.onSky : Theme.skyCard, in: .capsule)
                .overlay {
                    Capsule().strokeBorder(Theme.skyStroke, lineWidth: isPrimary ? 0 : Theme.Stroke.hairline)
                }
        }
        .buttonStyle(PressStyle())
    }
}
