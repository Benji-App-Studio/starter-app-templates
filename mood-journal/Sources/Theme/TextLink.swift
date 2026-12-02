import SwiftUI

/// A quiet text action (Restore, Terms, Privacy) with a 44 pt hit area.
struct TextLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
