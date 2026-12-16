import SwiftUI

/// The narrower capsule that closes a floating card ("Save").
struct FloatingCardButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.onAccent)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                .background(Theme.accent, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .padding(.horizontal, Theme.Spacing.section)
        .dynamicTypeSize(...Theme.Size.fixedControlType)
    }
}
