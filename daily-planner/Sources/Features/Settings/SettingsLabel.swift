import SwiftUI

/// A settings row title with its symbol on a small colored tile.
struct SettingsLabel: View {
    let title: String
    let symbol: String
    let color: TaskColor

    var body: some View {
        Label {
            Text(title).foregroundStyle(Theme.ink)
        } icon: {
            Image(systemName: symbol)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.onAccent)
                .frame(width: 28, height: 28)
                .background(color.color, in: .rect(cornerRadius: 7))
        }
    }
}
