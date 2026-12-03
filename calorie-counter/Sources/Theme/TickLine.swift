import SwiftUI

/// A green check circle beside a line of text, used on prediction cards and the privacy screen.
struct TickLine: View {
    let text: String
    var systemImage = "checkmark.circle.fill"

    var body: some View {
        Label {
            Text(text)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(Theme.tick)
                .font(.system(.title3))
        }
    }
}
