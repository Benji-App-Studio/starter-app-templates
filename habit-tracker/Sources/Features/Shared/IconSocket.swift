import SwiftUI

/// A habit's symbol set in a small sunken socket, for list rows.
struct IconSocket: View {
    let symbol: String

    var body: some View {
        Image(systemName: symbol)
            .font(.body)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .foregroundStyle(Theme.accent)
            .frame(width: Theme.Size.iconSocket, height: Theme.Size.iconSocket)
            .background(Theme.sunken, in: .rect(cornerRadius: Theme.Radius.small))
            .accessibilityHidden(true)
    }
}
