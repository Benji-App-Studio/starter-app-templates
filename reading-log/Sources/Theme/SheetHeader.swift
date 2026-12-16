import SwiftUI

/// The title row of every sheet: a serif title on the left and a close button on the right. Short
/// dialog-like sheets also show a round symbol before the title, as the reference's cards do.
struct SheetHeader: View {
    let title: String
    var symbol: String?
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                    .background(Theme.accentSoft, in: .circle)
                    .accessibilityHidden(true)
            }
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
