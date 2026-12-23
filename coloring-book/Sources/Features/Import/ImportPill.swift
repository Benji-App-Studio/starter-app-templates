import SwiftUI

/// The look of the two source buttons on the import sheet.
struct ImportPill: View {
    let title: String
    let systemImage: String
    let isFilled: Bool

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(Theme.Typeface.headline)
            .foregroundStyle(isFilled ? Theme.onAccent : Theme.ink)
            .padding(.horizontal, Theme.Spacing.xl)
            .frame(minWidth: Theme.Size.widePill, minHeight: Theme.Size.primaryButton)
            .background(isFilled ? Theme.accent : Theme.well, in: .capsule)
    }
}
