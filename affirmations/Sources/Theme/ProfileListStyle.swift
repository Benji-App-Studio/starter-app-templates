import SwiftUI

extension View {
    /// The look every list in Profile shares.
    func profileList() -> some View {
        font(Theme.Typeface.body)
            .labelStyle(.row)
            .foregroundStyle(Theme.ink)
            .tint(Theme.accent)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
    }
}
