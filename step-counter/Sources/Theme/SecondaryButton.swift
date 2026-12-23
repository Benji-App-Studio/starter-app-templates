import SwiftUI

/// A quieter full-width action, such as Skip or Not now.
struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.secondary)
                .frame(maxWidth: .infinity)
                .frame(minHeight: Theme.Size.tap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
