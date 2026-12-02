import SwiftUI

extension View {
    /// A picker shown as a menu in a settings row's right-hand column: the chosen value in ink,
    /// a full-height tap target, the row's title read by VoiceOver.
    func settingsMenu() -> some View {
        self
            .pickerStyle(.menu)
            .labelsHidden()
            .tint(Theme.ink)
            .frame(minHeight: Theme.Size.hit)
    }
}
