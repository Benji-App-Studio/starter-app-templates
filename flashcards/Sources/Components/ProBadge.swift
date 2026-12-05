import SwiftUI

struct ProBadge: View {
    var body: some View {
        Label("PRO", systemImage: "lock.fill")
            .labelStyle(.titleAndIcon)
            .font(Theme.Typeface.micro)
            .foregroundStyle(Theme.accent)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(Theme.accentSoft, in: .capsule)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Premium")
    }
}
