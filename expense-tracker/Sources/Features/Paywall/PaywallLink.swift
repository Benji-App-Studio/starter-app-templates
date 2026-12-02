import SwiftUI

/// One small text link with a full-size tap target.
struct PaywallLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .padding(.horizontal, Theme.Spacing.xs)
                .frame(minWidth: Theme.Size.hit, minHeight: Theme.Size.hit)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
