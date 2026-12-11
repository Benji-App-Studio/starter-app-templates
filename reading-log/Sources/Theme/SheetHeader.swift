import SwiftUI

/// The title row of every sheet: a serif title on the left and a close button on the right.
struct SheetHeader: View {
    let title: String
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Theme.Spacing.sm)
            CloseButton(action: onClose)
        }
        .padding(.leading, Theme.Spacing.gutter)
        .padding(.trailing, Theme.Spacing.xs)
        .padding(.top, Theme.Spacing.sm)
    }
}
