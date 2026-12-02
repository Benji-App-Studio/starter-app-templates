import SwiftUI

/// A tappable Settings row: the whole row is the target and dims while pressed.
struct SettingsButton: View {
    let title: String
    let symbol: String
    var accessory: String?
    var isDestructive = false
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            SettingsRowContent(title: title, symbol: symbol, accessory: accessory, isDestructive: isDestructive)
                .opacity(isEnabled ? 1 : Theme.Tint.disabled)
        }
        .buttonStyle(PressStyle())
    }
}
