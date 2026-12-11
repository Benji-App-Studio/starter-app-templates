import SwiftUI

/// The top of a sheet: an optional centred title and a round close button on the right.
struct SheetHeader: View {
    var title: String?
    let onClose: () -> Void

    var body: some View {
        ZStack {
            if let title {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Size.tap + Theme.Spacing.xs)
                    .accessibilityAddTraits(.isHeader)
            }
            HStack {
                Spacer()
                CircleButton(systemImage: "xmark", label: "Close", action: onClose)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.md)
    }
}
