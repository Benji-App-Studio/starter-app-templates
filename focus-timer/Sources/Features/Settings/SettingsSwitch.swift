import SwiftUI

/// A labelled switch in a settings well.
struct SettingsSwitch: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            Text(title)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
        }
        .toggleStyle(.ink)
    }
}
