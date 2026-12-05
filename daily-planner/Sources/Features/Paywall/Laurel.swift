import SwiftUI

/// A short promise between two laurel branches. Only things that are true of the app.
struct Laurel: View {
    let text: String

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "laurel.leading")
            Text(text)
                .font(Theme.Typeface.caption.weight(.semibold))
                .multilineTextAlignment(.center)
            Image(systemName: "laurel.trailing")
        }
        .foregroundStyle(Theme.secondary)
        .frame(maxWidth: .infinity)
    }
}
