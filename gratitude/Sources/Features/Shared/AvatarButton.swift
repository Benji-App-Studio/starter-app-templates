import SwiftUI

/// The round initial at the top left of every tab. Opens Profile & Settings.
struct AvatarButton: View {
    let name: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(initial)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.avatar, height: Theme.Size.avatar)
                .background(Theme.accentSoft, in: .circle)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Profile and settings")
    }

    private var initial: String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        return trimmed.first.map { String($0).uppercased() } ?? "☺︎"
    }
}
