import SwiftUI

/// The close button row at the top of the plan's lesson sheets.
struct SheetHeader: View {
    let title: String
    let onClose: () -> Void

    var body: some View {
        HStack {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.muted)
            Spacer()
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                    .background(Theme.well, in: .circle)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Close")
        }
        .padding(.leading, Theme.Spacing.gutter)
        .padding(.trailing, Theme.Spacing.sm)
        .padding(.top, Theme.Spacing.sm)
    }
}
