import SwiftUI

/// The outlined capsule that opens the photo picker in a log sheet.
struct PhotoPill: View {
    let title: String

    var body: some View {
        Text(title)
            .font(Theme.Typeface.body.weight(.medium))
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.xl)
            .frame(minHeight: Theme.Size.minTap)
            .background(Theme.surface, in: .capsule)
            .overlay { Capsule().strokeBorder(Theme.ink.opacity(0.15), lineWidth: 1) }
            .contentShape(.capsule)
    }
}
