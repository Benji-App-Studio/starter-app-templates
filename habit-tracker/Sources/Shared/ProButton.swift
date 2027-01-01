import SwiftUI

/// Opens the price page for something that is locked.
struct ProButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: "lock.fill")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(Theme.accent, in: .capsule)
        }
        .buttonStyle(PressStyle())
    }
}
