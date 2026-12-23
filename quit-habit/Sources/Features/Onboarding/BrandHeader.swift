import SwiftUI

/// The app icon and name side by side, at the top of the welcome page.
struct BrandHeader: View {
    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Art.brandMark.image
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.brandMark, height: Theme.Size.brandMark)
                .clipShape(.rect(cornerRadius: Theme.Radius.brandMark, style: .continuous))
            Text(AppConfig.name)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
        }
        .padding(.top, Theme.Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
