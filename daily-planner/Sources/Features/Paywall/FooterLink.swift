import SwiftUI

/// One small paywall footer link with a full 44 pt target.
struct FooterLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .lineLimit(1)
                .frame(minWidth: Theme.Size.target, minHeight: Theme.Size.target)
                .contentShape(.rect)
        }
    }
}
